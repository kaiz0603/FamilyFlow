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
import 'package:familyflow/l10n/app_localizations.dart';
import 'package:familyflow/ui/features/kudos/view_models/kudos_view_model.dart';
import 'package:familyflow/ui/features/kudos/views/kudos_screen.dart';
import 'package:familyflow/utils/result.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show seedFamily;
import 'helpers.dart';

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

  group('Kudos UI', () {
    setUp(() => seedFamily(db));

    final send = find.widgetWithText(FilledButton, 'Send');
    bool enabled(WidgetTester t, Finder button) =>
        t.widget<FilledButton>(button).onPressed != null;

    Future<void> openHome(WidgetTester t, TestApp app, String lang) async {
      await t.pumpWidget(app.widget(locale: Locale(lang)));
      await t.pumpAndSettle();
    }

    Future<void> showCard(WidgetTester t, AppLocalizations l) async {
      final title = find.text(l.kudosTitle);
      await t.scrollUntilVisible(
        title,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(title);
      await t.pumpAndSettle();
    }

    Future<AppLocalizations> openJar(
      WidgetTester t, {
      String uid = 'kai',
      String lang = 'en',
      KudosRepository? kudos,
    }) async {
      final l = lookupAppLocalizations(Locale(lang));
      await openHome(t, TestApp(signedInUid: uid, db: db)..kudos = kudos, lang);
      await showCard(t, l);
      await t.tap(find.text(l.kudosTitle));
      await t.pumpAndSettle();
      expect(find.byType(KudosScreen), findsOneWidget);
      return l;
    }

    Future<void> openSheet(WidgetTester t, AppLocalizations l) async {
      await t.tap(find.text(l.kudosGive));
      await t.pumpAndSettle();
    }

    testWidgets('the card is hidden in a Family of one', (t) async {
      await db.doc('families/f1/members/kai').delete();
      await db.doc('families/f1/members/mia').delete();
      await openHome(t, TestApp(signedInUid: 'mom', db: db), 'en');
      await t.scrollUntilVisible(
        find.text('Recent activity'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Kudos Jar', skipOffstage: false), findsNothing);
    });

    for (final lang in ['en', 'zh']) {
      testWidgets('$lang: the card invites, then shows the newest', (t) async {
        final l = lookupAppLocalizations(Locale(lang));
        await openHome(t, TestApp(signedInUid: 'mom', db: db), lang);
        await showCard(t, l);
        expect(find.text(l.kudosEmpty), findsOneWidget);

        await addKudos(db, 'old', from: 'mom', to: 'kai', text: 'Older one');
        await addKudos(
          db,
          'new',
          from: 'kai',
          to: 'mom',
          text: 'Newer one',
          at: DateTime(2026, 12, 20),
        );
        await t.pumpAndSettle();
        expect(find.text('Kai → Mom'), findsOneWidget);
        expect(find.text('Newer one'), findsOneWidget);
        expect(find.text('Older one'), findsNothing);
        expect(find.text(l.kudosEmpty), findsNothing);
      });

      testWidgets('$lang: the jar and the sheet are accessible at 200% text', (
        t,
      ) async {
        final semantics = t.ensureSemantics();
        phoneAt200(t);
        Future<void> meetsGuidelines() async {
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(t, meetsGuideline(textContrastGuideline));
        }

        await addKudos(db, 'k1', from: 'mom', to: 'kai', text: 'Thanks ' * 17);
        final l = await openJar(t, lang: lang);
        expect(
          find.bySemanticsLabel(RegExp('^${l.kudosFromToLabel('Mom', 'Kai')}')),
          findsOne,
        );
        await meetsGuidelines();
        await openSheet(t, l);
        expect(find.text(l.kudosRecipient), findsOneWidget);
        await meetsGuidelines();
        semantics.dispose();
      });
    }

    testWidgets('lists the newest first, also from a former Member', (t) async {
      await addKudos(db, 'old', from: 'gone', to: 'kai', text: 'Older one');
      await addKudos(
        db,
        'new',
        from: 'mom',
        to: 'mia',
        text: 'Newer one',
        at: DateTime(2026, 12, 20),
      );
      await openJar(t);
      expect(find.text('Former member → Kai'), findsOneWidget);
      expect(find.text('Mom → Mia'), findsOneWidget);
      expect(find.text('Dec 1, 2026'), findsOneWidget);
      expect(find.text('Dec 20, 2026'), findsOneWidget);
      expect(
        t.getTopLeft(find.text('Newer one')).dy,
        lessThan(t.getTopLeft(find.text('Older one')).dy),
      );
    });

    testWidgets('a Child thanks a Parent, helped by a starter', (t) async {
      final l = await openJar(t);
      expect(find.text(l.kudosEmpty), findsOneWidget);
      await openSheet(t, l);
      expect(find.text(l.kudosNotice), findsOneWidget);
      expect(enabled(t, send), isFalse);

      await t.tap(find.widgetWithText(ChoiceChip, 'Mom'));
      await t.tap(find.text('Thank you for helping with …'));
      await t.pumpAndSettle();
      final field = find.byType(TextField);
      expect(
        t.widget<TextField>(field).controller!.text,
        'Thank you for helping with ',
      );
      expect(enabled(t, send), isFalse, reason: 'the starter is unfinished');
      expect(find.text(l.kudosFinish), findsOneWidget);

      await t.enterText(field, 'Thank you for helping with maths');
      await t.pumpAndSettle();
      expect(enabled(t, send), isTrue);
      await t.ensureVisible(send);
      await t.tap(send);
      await t.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Kai → Mom'), findsOneWidget);
      expect(find.text('Thank you for helping with maths'), findsOneWidget);
      final doc = (await db.collection('families/f1/kudos').get()).docs.single;
      expect((doc['fromUid'], doc['toUid']), ('kai', 'mom'));
    });

    testWidgets('two quick taps send one Kudos', (t) async {
      final l = await openJar(t);
      await openSheet(t, l);
      await t.tap(find.widgetWithText(ChoiceChip, 'Mom'));
      await t.enterText(find.byType(TextField), 'Thanks');
      await t.pumpAndSettle();
      await t.ensureVisible(send);
      // On a slow frame both taps are handled in one go, before the sheet
      // closes; tester.tap leaves a gap between them.
      t.widget<FilledButton>(send).onPressed!
        ..call()
        ..call();
      await t.pumpAndSettle();
      expect(await stored(), 1);
      expect(find.byType(KudosScreen), findsOneWidget);
    });

    testWidgets('starters never replace own words', (t) async {
      final l = await openJar(t);
      await openSheet(t, l);
      Iterable<ActionChip> starters() =>
          t.widgetList<ActionChip>(find.byType(ActionChip));
      expect(starters(), hasLength(6));
      expect(starters().every((c) => c.onPressed != null), isTrue);

      // An untouched starter can be swapped for another one.
      await t.tap(find.text(l.kudosStarterHelp));
      await t.pumpAndSettle();
      expect(starters().every((c) => c.onPressed != null), isTrue);

      await t.enterText(find.byType(TextField), 'My words');
      await t.pumpAndSettle();
      expect(starters().every((c) => c.onPressed == null), isTrue);

      await t.enterText(find.byType(TextField), '');
      await t.pumpAndSettle();
      expect(starters().every((c) => c.onPressed != null), isTrue);
    });

    testWidgets('a text the rules would refuse cannot be sent', (t) async {
      final l = await openJar(t);
      await openSheet(t, l);
      await t.tap(find.widgetWithText(ChoiceChip, 'Mom'));
      await t.enterText(find.byType(TextField), '🎉' * 60);
      await t.pumpAndSettle();
      expect(find.text('120/120'), findsOneWidget);
      expect(enabled(t, send), isTrue);

      await t.enterText(find.byType(TextField), '🎉' * 61);
      await t.pumpAndSettle();
      expect(find.text('122/120'), findsOneWidget);
      expect(find.text(l.kudosTooLong), findsOneWidget);
      expect(enabled(t, send), isFalse);
    });

    testWidgets('the only other Member is already chosen', (t) async {
      await db.doc('families/f1/members/mia').delete();
      final l = await openJar(t);
      await openSheet(t, l);
      expect(t.widget<ChoiceChip>(find.byType(ChoiceChip)).selected, isTrue);
      await t.enterText(find.byType(TextField), 'Thanks');
      await t.pumpAndSettle();
      expect(enabled(t, send), isTrue);
    });

    testWidgets('Kudos never move to another Member when theirs leaves', (
      t,
    ) async {
      final l = await openJar(t);
      await openSheet(t, l);
      await t.tap(find.widgetWithText(ChoiceChip, 'Mia'));
      await t.enterText(find.byType(TextField), 'Thanks, Mia');
      await t.pumpAndSettle();
      expect(enabled(t, send), isTrue);

      await db.doc('families/f1/members/mia').delete();
      await t.pumpAndSettle();
      expect(t.widget<ChoiceChip>(find.byType(ChoiceChip)).selected, isFalse);
      expect(enabled(t, send), isFalse);
    });

    testWidgets('losing the Family is explained, not an endless spinner', (
      t,
    ) async {
      final l = await openJar(t);
      await openSheet(t, l);
      await db.doc('users/kai').update({'familyId': null});
      // Not pumpAndSettle: a spinner never settles.
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(send, findsNothing);
      expect(find.text(l.kudosNoFamily), findsNWidgets(2));
    });

    testWidgets('Send stays above the system navigation bar', (t) async {
      t.view.padding = FakeViewPadding(bottom: 48 * t.view.devicePixelRatio);
      addTearDown(t.view.reset);
      final l = await openJar(t);
      await openSheet(t, l);
      await t.ensureVisible(send);
      await t.pumpAndSettle();
      final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
      expect(t.getBottomLeft(send).dy, lessThanOrEqualTo(screen - 48));
    });

    testWidgets('the typed text stays above the keyboard at 200% text', (
      t,
    ) async {
      phoneAt200(t);
      final l = await openJar(t);
      await openSheet(t, l);
      final field = find.byType(EditableText);
      await t.ensureVisible(field);
      await t.tap(field);
      const keyboard = 380.0;
      t.view.viewInsets = FakeViewPadding(
        bottom: keyboard * t.view.devicePixelRatio,
      );
      await t.pumpAndSettle();
      await t.enterText(field, 'Thanks');
      await t.pumpAndSettle();
      final editable = t.state<EditableTextState>(field).renderEditable;
      final caret = editable.localToGlobal(
        editable.getLocalRectForCaret(const TextPosition(offset: 6)).bottomLeft,
      );
      final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
      expect(caret.dy, lessThanOrEqualTo(screen - keyboard));
    });

    testWidgets('a Parent deletes any Kudos after confirming', (t) async {
      await addKudos(db, 'k1', from: 'kai', to: 'mia', text: 'Hi Mia');
      final l = await openJar(t, uid: 'mom');
      Finder inDialog(String label) => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(label),
      );
      await t.tap(find.byTooltip(l.delete));
      await t.pumpAndSettle();
      expect(inDialog(l.kudosDeleteTitle), findsOneWidget);
      await t.tap(inDialog(l.cancel));
      await t.pumpAndSettle();
      expect(find.text('Hi Mia'), findsOneWidget);

      await t.tap(find.byTooltip(l.delete));
      await t.pumpAndSettle();
      await t.tap(inDialog(l.delete));
      await t.pumpAndSettle();
      expect(find.text('Hi Mia'), findsNothing);
      expect(find.text(l.kudosEmpty), findsOneWidget);
    });

    testWidgets("nobody else's Kudos can be deleted by a Child", (t) async {
      await addKudos(db, 'k1', from: 'mom', to: 'kai', text: 'Hi Kai');
      final l = await openJar(t, uid: 'mia');
      expect(find.text('Hi Kai'), findsOneWidget);
      expect(find.byTooltip(l.delete), findsNothing);
    });

    testWidgets('a read error is shown, not an endless spinner', (t) async {
      final l = await openJar(t, kudos: _DeniedKudos(db));
      expect(find.text(l.errPermissionDenied), findsOneWidget);
      expect(find.text(l.kudosEmpty), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
