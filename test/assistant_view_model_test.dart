import 'dart:async';

import 'package:familyflow/app/session.dart';
import 'package:familyflow/data/repositories/assessment_repository.dart';
import 'package:familyflow/data/repositories/assistant_repository.dart';
import 'package:familyflow/data/repositories/auth_repository.dart';
import 'package:familyflow/data/repositories/challenge_repository.dart';
import 'package:familyflow/data/repositories/content_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/data/repositories/profile_repository.dart';
import 'package:familyflow/ui/features/assistant/view_models/assistant_view_model.dart';
import 'package:familyflow/ui/features/compare/view_models/compare_view_model.dart';
import 'package:familyflow/utils/result.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show addAssessment, seedFamily;
import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeFirebaseFirestore db;
  late FakeAssistantService service;
  late AssistantRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = FakeFirebaseFirestore();
    await seedFamily(db);
    await addAssessment(db, rater: 'mom', w: 70, d: 40, at: DateTime(2026));
    service = FakeAssistantService();
    repo = AssistantRepository(service);
  });

  Future<AssistantViewModel> vmFor(String uid) async {
    final session = Session(
      auth: AuthRepository(
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid)),
      ),
      profiles: ProfileRepository(db),
    );
    await pumpEventQueue();
    final compare = CompareViewModel(
      session: session,
      families: FamilyRepository(db),
      assessmentRepo: AssessmentRepository(db),
    );
    final vm = AssistantViewModel(
      session: session,
      repo: repo,
      compare: compare,
      challenges: ChallengeRepository(db),
      content: ContentRepository(),
    );
    await pumpEventQueue();
    return vm;
  }

  test('a Child under 19 by year is locked out', () async {
    final vm = await vmFor('kai'); // seeded 14 years old
    expect(vm.access, AssistantAccess.underAge);
  });

  test('emulator mode never calls Gemini', () async {
    service.available = false;
    final vm = await vmFor('mom');
    expect(vm.access, AssistantAccess.emulator);
    await vm.send('hi');
    expect(service.calls, isEmpty);
  });

  test('send streams a reply, keeps it and sends nameless context', () async {
    service.chunks = ['Try ', 'asking.'];
    final vm = await vmFor('mom');
    expect(vm.access, AssistantAccess.allowed);
    final done = vm.send('My son ignores me');
    expect(vm.messages.single.text, 'My son ignores me');
    expect(vm.sending, isTrue);
    await done;
    expect(vm.sending, isFalse);
    expect(vm.messages.last.text, 'Try asking.');
    expect(vm.messages.last.fromUser, isFalse);
    expect(await repo.load('mom'), vm.messages);
    final sys = service.calls.single.systemInstruction;
    expect(sys, contains('your child 1'));
    expect(sys, contains('70'));
    for (final name in ['Mom', 'Kai', 'Mia', 'Lims']) {
      expect(sys, isNot(contains(name)));
    }
  });

  test('an error keeps the question and retry sends it again', () async {
    service.error = const AppException(AppError.assistantBusy);
    final vm = await vmFor('mom');
    await vm.send('hello');
    expect(vm.error, AppError.assistantBusy);
    expect(vm.messages.single.fromUser, isTrue);
    expect(await repo.load('mom'), isEmpty);

    service.error = null;
    await vm.retry();
    expect(vm.error, isNull);
    expect(service.calls.last.message, 'hello');
    expect(service.calls.last.history, isEmpty);
    expect(vm.messages.map((m) => m.fromUser), [true, false]);
  });

  test('a new question replaces a failed one, so turns alternate', () async {
    service.error = const AppException(AppError.assistantBusy);
    final vm = await vmFor('mom');
    await vm.send('first');
    service.error = null;
    await vm.send('second');
    expect(service.calls.last.history, isEmpty);
    expect(vm.messages.map((m) => m.text), ['second', 'OK']);
  });

  test('a reply that ends after the screen closed is not saved', () async {
    service.gate = Completer<void>();
    final vm = await vmFor('mom');
    final done = vm.send('hi');
    await pumpEventQueue();
    vm.dispose();
    await repo.clearAll(); // what sign-out does
    service.gate!.complete();
    await done;
    expect(await repo.load('mom'), isEmpty);
  });

  test('an empty reply is an error, not an answer', () async {
    final reports = <String>[];
    final original = reportError;
    reportError = (label, _) => reports.add(label);
    addTearDown(() => reportError = original);
    service.chunks = [];
    final vm = await vmFor('mom');
    await vm.send('hi');
    expect(vm.error, AppError.unknown);
    expect(reports, ['assistant/empty-reply']);
    expect(vm.messages.single.fromUser, isTrue);
    expect(await repo.load('mom'), isEmpty);
  });

  test('the active Challenge is part of the context', () async {
    await db.doc('families/f1/challenges/c1').set({
      'adviceId': 'a1',
      'title': 'Ten minutes of talk',
      'createdBy': 'mom',
      'participants': ['mom', 'kai'],
      'startDate': '2026-12-01',
      'endDate': '2026-12-07',
      'status': 'active',
      'finished': false,
      'checkIns': {
        'mom': ['2026-12-01', '2026-12-02'],
      },
      'createdAt': DateTime(2026, 12),
    });
    final vm = await vmFor('mom');
    await vm.send('hi');
    expect(
      service.calls.single.systemInstruction,
      contains('Ten minutes of talk'),
    );
  });

  test('clear empties the conversation and storage', () async {
    final vm = await vmFor('mom');
    await vm.send('hi');
    await vm.clear();
    expect(vm.messages, isEmpty);
    expect(await repo.load('mom'), isEmpty);
  });

  test('history comes back when the screen opens again', () async {
    await (await vmFor('mom')).send('hi');
    final again = await vmFor('mom');
    expect(again.messages, hasLength(2));
  });

  test(
    'sayItBetterMode adds rehearsal directive and resets after send',
    () async {
      final vm = await vmFor('mom');
      expect(vm.sayItBetterMode, isFalse);
      vm.toggleSayItBetterMode();
      expect(vm.sayItBetterMode, isTrue);

      await vm.send('Why are you always on your phone?!');
      expect(vm.sayItBetterMode, isFalse);
      expect(
        service.calls.single.systemInstruction,
        contains('Say It Better rehearsal'),
      );
    },
  );

  test('retry preserves sayItBetter directive after a failed turn', () async {
    service.error = const AppException(AppError.assistantBusy);
    final vm = await vmFor('mom');
    vm.setSayItBetterMode(true);
    await vm.send('Stop slamming the door!');
    expect(vm.error, AppError.assistantBusy);

    service.error = null;
    await vm.retry();
    expect(service.calls, hasLength(2));
    expect(
      service.calls.last.systemInstruction,
      contains('Say It Better rehearsal'),
    );
  });

  test(
    'adviceById resolves local Advice cards for inline challenges',
    () async {
      final vm = await vmFor('mom');
      final matched = vm.adviceById('p-authoritative-screens-1');
      expect(matched, isNotNull);
      expect(matched!.tags, contains('screens'));
      expect(vm.adviceById('non-existent'), isNull);
    },
  );
}
