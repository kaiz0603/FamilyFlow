import 'dart:async';

import 'package:familyflow/app/session.dart';
import 'package:familyflow/data/repositories/assessment_repository.dart';
import 'package:familyflow/data/repositories/auth_repository.dart';
import 'package:familyflow/data/repositories/content_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/data/repositories/profile_repository.dart';
import 'package:familyflow/domain/assessment/scoring.dart';
import 'package:familyflow/domain/models/assessment.dart';
import 'package:familyflow/domain/models/user_profile.dart';
import 'package:familyflow/ui/features/assessment/view_models/assessment_view_model.dart';
import 'package:familyflow/utils/result.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show addAssessment;
import 'helpers.dart';

/// A list that never arrives, e.g. a slow first load.
class _SilentRepository extends AssessmentRepository {
  _SilentRepository(super.db);

  final list = StreamController<List<Assessment>>();

  @override
  Stream<List<Assessment>> watchFamily(String fid) => list.stream;
}

/// The list already holds the new Assessment when `save` returns, as with the
/// real SDK's local cache.
class _InstantListRepository extends AssessmentRepository {
  _InstantListRepository(super.db);

  @override
  Future<Result<String>> save({
    required String fid,
    required String uid,
    required Perspective perspective,
    required String subjectParentId,
    required Map<String, int> answers,
    required Scores scores,
    required String contentVersion,
  }) async {
    final result = await super.save(
      fid: fid,
      uid: uid,
      perspective: perspective,
      subjectParentId: subjectParentId,
      answers: answers,
      scores: scores,
      contentVersion: contentVersion,
    );
    await pumpEventQueue();
    return result;
  }
}

void answerAll(AssessmentViewModel vm, int value) {
  vm.start();
  for (var i = 0; i < 24; i++) {
    vm.answer(value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for content
  late FakeFirebaseFirestore db;
  late AssessmentRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = FakeFirebaseFirestore();
    repo = AssessmentRepository(db);
    await db
        .doc('users/kid')
        .set(
          profileDoc(
            name: 'Kid',
            role: 'child',
            birthYear: DateTime.now().year - 14,
          )..['familyId'] = 'f1',
        );
    await db.doc('families/f1').set({
      'name': 'F',
      'createdBy': 'mom',
      'memberIds': ['mom', 'kid'],
    });
    await db.doc('families/f1/members/kid').set({
      'role': 'child',
      'displayName': 'Kid',
    });
    await db.doc('families/f1/members/mom').set({
      'role': 'parent',
      'displayName': 'Mom',
    });
  });

  Future<AssessmentViewModel> runFor(
    String uid,
    String subject,
    String name, {
    AssessmentRepository? assessments,
    bool settle = true,
  }) async {
    final session = Session(
      auth: AuthRepository(
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid)),
      ),
      profiles: ProfileRepository(db),
    );
    await pumpEventQueue();
    final vm = AssessmentViewModel(
      session: session,
      content: ContentRepository(),
      assessments: assessments ?? repo,
      subjectParentId: subject,
      subjectName: name,
    );
    if (settle) await pumpEventQueue();
    return vm;
  }

  test(
    'a child rates a parent: scores to the family, answers kept private',
    () async {
      final vm = await runFor('kid', 'mom', 'Mom');
      expect(vm.step, AssessmentStep.intro);
      expect(vm.perspective, Perspective.childView);
      expect(vm.itemText(vm.items.first), contains('Mom'));

      vm.start();
      for (var i = 0; i < 24; i++) {
        vm.answer(5);
      }
      expect(vm.allAnswered, isTrue);
      await vm.submit();
      await pumpEventQueue(); // submit does not wait for the write

      expect(vm.step, AssessmentStep.result);
      expect(vm.scores!.warmth, 67); // 8 × 5 and 4 reverse items flipped to 1
      expect(vm.advice, isNotEmpty);
      expect(
        vm.advice.every(
          (a) => a.role == Role.child && a.style == vm.scores!.style,
        ),
        isTrue,
      );

      final saved =
          (await db.collection('families/f1/assessments').get()).docs.single;
      expect(saved['perspective'], 'child_view');
      expect(saved['subjectParentId'], 'mom');
      expect(saved.data().containsKey('answers'), isFalse);
      final private = await db.doc('users/kid/answers/${saved.id}').get();
      expect((private['answers'] as Map).length, 24);
      final activity =
          (await db.collection('families/f1/activity').get()).docs.single;
      expect(activity['type'], 'assessment_done');
    },
  );

  test(
    'previous is the Assessment before this one, also on a second retake',
    () async {
      await addAssessment(db, rater: 'kid', w: 35, d: 45, at: DateTime(2026));
      final instant = _InstantListRepository(db);
      final first = await runFor('kid', 'mom', 'Mom', assessments: instant);
      answerAll(first, 3);
      await first.submit();
      expect(first.previous!.warmth, 35);

      final second = await runFor('kid', 'mom', 'Mom', assessments: instant);
      answerAll(second, 5);
      await second.submit();
      expect(second.previous!.warmth, 50);
    },
  );

  test('a first Assessment has no previous', () async {
    final vm = await runFor('kid', 'mom', 'Mom');
    answerAll(vm, 3);
    await vm.submit();
    expect(vm.step, AssessmentStep.result);
    expect(vm.previous, isNull);
  });

  test('submitting does not wait for the list; leaving cancels it', () async {
    final silent = _SilentRepository(db);
    final vm = await runFor('kid', 'mom', 'Mom', assessments: silent);
    answerAll(vm, 3);
    await vm.submit();
    expect(vm.step, AssessmentStep.result);
    expect(vm.previous, isNull);
    expect(silent.list.hasListener, isTrue);
    vm.dispose();
    expect(silent.list.hasListener, isFalse);
  });

  test('leaving while submitting still saves, without notifying', () async {
    final vm = await runFor('kid', 'mom', 'Mom');
    answerAll(vm, 3);
    final submitting = vm.submit();
    vm.dispose();
    await submitting;
    await pumpEventQueue(); // submit does not wait for the write
    expect(
      (await db.collection('families/f1/assessments').get()).docs,
      hasLength(1),
    );
    expect(await repo.loadDraft('kid', 'mom'), isEmpty);
  });

  test('leaving while loading does not notify', () async {
    final vm = await runFor('kid', 'mom', 'Mom', settle: false);
    expect(vm.step, AssessmentStep.loading);
    vm.dispose();
    await pumpEventQueue();
    expect(vm.step, AssessmentStep.intro); // it did finish, after dispose
  });

  test('clearDrafts removes the drafts of one user only', () async {
    await repo.saveDraft('kid', 'mom', {'q1': 3});
    await repo.saveDraft('kid', 'dad', {'q1': 4});
    await repo.saveDraft('other', 'mom', {'q1': 2});
    await repo.clearDrafts('kid');
    expect(await repo.loadDraft('kid', 'mom'), isEmpty);
    expect(await repo.loadDraft('kid', 'dad'), isEmpty);
    expect(await repo.loadDraft('other', 'mom'), {'q1': 2});
  });

  test('a half-finished assessment resumes from the device draft', () async {
    final first = await runFor('kid', 'mom', 'Mom');
    first.start();
    for (var i = 0; i < 5; i++) {
      first.answer(4);
    }
    await pumpEventQueue();

    final again = await runFor('kid', 'mom', 'Mom');
    expect(again.hasDraft, isTrue);
    expect(again.index, 5);
  });

  test('leaving a family deletes your own assessments', () async {
    final vm = await runFor('kid', 'mom', 'Mom');
    vm.start();
    for (var i = 0; i < 24; i++) {
      vm.answer(3);
    }
    await vm.submit();
    await FamilyRepository(db).leave('f1', 'kid');
    expect(
      (await db.collection('families/f1/assessments').get()).docs,
      isEmpty,
    );
  });

  test('deleting the profile deletes the private answers', () async {
    final vm = await runFor('kid', 'mom', 'Mom');
    vm.start();
    for (var i = 0; i < 24; i++) {
      vm.answer(3);
    }
    await vm.submit();
    await ProfileRepository(db).delete('kid');
    expect((await db.collection('users/kid/answers').get()).docs, isEmpty);
    expect((await db.doc('users/kid').get()).exists, isFalse);
  });
}
