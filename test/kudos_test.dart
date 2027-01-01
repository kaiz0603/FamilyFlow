import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:familyflow/app/session.dart';
import 'package:familyflow/data/repositories/auth_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/data/repositories/kudos_repository.dart';
import 'package:familyflow/data/repositories/profile_repository.dart';
import 'package:familyflow/domain/models/family.dart';
import 'package:familyflow/domain/models/kudos.dart';
import 'package:familyflow/domain/models/user_profile.dart';
import 'package:familyflow/ui/features/kudos/view_models/kudos_view_model.dart';
import 'package:familyflow/utils/result.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show seedFamily;

/// A Member list that arrives only when the test says so.
class _SlowFamilies extends FamilyRepository {
  _SlowFamilies(super.db);
  final members = StreamController<List<Member>?>();
  @override
  Stream<List<Member>?> watchMembers(String fid, String uid) => members.stream;
}

/// What the app sees when the rules for Kudos are not deployed.
class _DeniedKudos extends KudosRepository {
  _DeniedKudos(super.db);
  @override
  Stream<List<Kudos>> watchRecent(String fid, {required int limit}) =>
      Stream.error(
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      );
}

Future<void> addKudos(
  FakeFirebaseFirestore db,
  String id, {
  required String from,
  required String to,
  String text = 'Thanks',
  DateTime? at,
}) => db.doc('families/f1/kudos/$id').set({
  'fromUid': from,
  'toUid': to,
  'text': text,
  'createdAt': Timestamp.fromDate(at ?? DateTime(2026, 12)),
});

void main() {
  late FakeFirebaseFirestore db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = FakeFirebaseFirestore();
  });

  Future<int> stored() async =>
      (await db.collection('families/f1/kudos').get()).docs.length;

  test('text length counts like the rules, not like the eye', () {
    expect(Kudos.isValidText('a' * 120), isTrue);
    expect(Kudos.isValidText('a' * 121), isFalse);
    expect(Kudos.isValidText('🎉' * 60), isTrue);
    expect(Kudos.isValidText('🎉' * 61), isFalse);
    expect(Kudos.isValidText('   '), isFalse);
    expect(Kudos.isValidText(' ${'a' * 120} '), isTrue);
  });

  test(
    'KudosRepository sends a trimmed Kudos, lists the newest first, deletes',
    () async {
      final repo = KudosRepository(db);
      await repo.send(
        fid: 'f1',
        fromUid: 'kai',
        toUid: 'mom',
        text: '  Thanks  ',
      );
      await pumpEventQueue();
      final sent = (await repo.watchRecent('f1', limit: 50).first).single;
      expect((sent.fromUid, sent.toUid, sent.text), ('kai', 'mom', 'Thanks'));

      await db.doc('families/f1/kudos/old').set({
        'fromUid': 'mom',
        'toUid': 'kai',
        'text': 'Old',
        'createdAt': Timestamp.fromDate(DateTime(2026)),
      });
      expect(
        [for (final k in await repo.watchRecent('f1', limit: 50).first) k.text],
        ['Thanks', 'Old'],
      );
      expect(await repo.watchRecent('f1', limit: 1).first, hasLength(1));

      await repo.delete('f1', sent.id);
      await pumpEventQueue();
      expect((await repo.watchRecent('f1', limit: 50).first).single.id, 'old');
    },
  );

  group('KudosViewModel', () {
    setUp(() => seedFamily(db));

    Future<KudosViewModel> vmFor(
      String uid, {
      MockFirebaseAuth? auth,
      FamilyRepository? families,
      KudosRepository? kudos,
    }) async {
      final vm = KudosViewModel(
        session: Session(
          auth: AuthRepository(
            auth ??
                MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid)),
          ),
          profiles: ProfileRepository(db),
        ),
        families: families ?? FamilyRepository(db),
        kudos: kudos ?? KudosRepository(db),
      );
      addTearDown(vm.dispose);
      await pumpEventQueue();
      return vm;
    }

    test('sends to another Member', () async {
      final vm = await vmFor('kai');
      expect(vm.loaded, isTrue);
      expect(vm.others.map((m) => m.uid), ['mom', 'mia']);
      expect(await vm.send(toUid: 'mom', text: ' Thanks '), isTrue);
      await pumpEventQueue();
      final sent = vm.kudos.single;
      expect((sent.fromUid, sent.toUid, sent.text), ('kai', 'mom', 'Thanks'));
      expect(vm.nameOf('mom'), 'Mom');
      expect(vm.nameOf('gone'), isNull);
    });

    test('refuses a wrong recipient or text', () async {
      final vm = await vmFor('kai');
      for (final (to, text) in [
        ('kai', 'Thanks'),
        ('stranger', 'Thanks'),
        ('mom', '  '),
        ('mom', 'a' * 121),
      ]) {
        expect(
          await vm.send(toUid: to, text: text),
          isFalse,
          reason: to,
        );
      }
      await pumpEventQueue();
      expect(await stored(), 0);
    });

    test('refuses a recipient who has left meanwhile', () async {
      final vm = await vmFor('kai');
      await db.doc('families/f1/members/mia').delete();
      await pumpEventQueue();
      expect(vm.others.map((m) => m.uid), ['mom']);
      expect(await vm.send(toUid: 'mia', text: 'Thanks'), isFalse);
      await pumpEventQueue();
      expect(await stored(), 0);
    });

    test('the sender, the recipient and a Parent can delete', () async {
      await addKudos(db, 'between', from: 'kai', to: 'mia');
      for (final uid in ['kai', 'mia', 'mom']) {
        final vm = await vmFor(uid);
        expect(vm.canDelete(vm.kudos.single), isTrue, reason: uid);
      }
      await addKudos(db, 'between', from: 'mom', to: 'kai');
      final mia = await vmFor('mia');
      expect(mia.canDelete(mia.kudos.single), isFalse);

      final mom = await vmFor('mom');
      await mom.delete(mom.kudos.single);
      await pumpEventQueue();
      expect(mom.kudos, isEmpty);
      expect(await stored(), 0);
    });

    test('is not loaded before the names are there', () async {
      await addKudos(db, 'k1', from: 'mom', to: 'kai');
      final families = _SlowFamilies(db);
      final vm = await vmFor('kai', families: families);
      expect(vm.loaded, isFalse);
      families.members.add(const [
        Member(uid: 'mom', role: Role.parent, displayName: 'Mom'),
        Member(uid: 'kai', role: Role.child, displayName: 'Kai'),
      ]);
      await pumpEventQueue();
      expect(vm.loaded, isTrue);
      expect(vm.nameOf(vm.kudos.single.fromUid), 'Mom');
    });

    test('a read error ends the loading', () async {
      final vm = await vmFor('kai', kudos: _DeniedKudos(db));
      expect(vm.loaded, isTrue);
      expect(vm.error, AppError.permissionDenied);
      expect(vm.kudos, isEmpty);
    });

    test('signing out clears everything', () async {
      await addKudos(db, 'k1', from: 'mom', to: 'kai');
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'kai'),
      );
      final vm = await vmFor('kai', auth: auth);
      expect(vm.kudos, hasLength(1));
      await auth.signOut();
      await pumpEventQueue();
      expect(vm.kudos, isEmpty);
      expect(vm.others, isEmpty);
      expect(vm.error, isNull);
      expect(vm.loaded, isFalse);
    });
  });
}
