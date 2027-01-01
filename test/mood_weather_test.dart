import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:familyflow/app/session.dart';
import 'package:familyflow/data/repositories/auth_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/data/repositories/mood_weather_repository.dart';
import 'package:familyflow/data/repositories/profile_repository.dart';
import 'package:familyflow/domain/models/challenge.dart';
import 'package:familyflow/domain/models/mood_weather.dart';
import 'package:familyflow/domain/models/user_profile.dart';
import 'package:familyflow/ui/features/mood_weather/views/mood_weather_card.dart';
import 'package:familyflow/ui/features/mood_weather/views/mood_weather_screen.dart';
import 'package:familyflow/ui/features/mood_weather/view_models/mood_weather_view_model.dart';
import 'package:familyflow/utils/result.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  group('MoodWeather domain', () {
    test('a note holds up to 120 UTF-16 units after trimming', () {
      expect(MoodCheckIn.isValidNote(''), isTrue);
      expect(MoodCheckIn.isValidNote(' ${'a' * 120} '), isTrue);
      expect(MoodCheckIn.isValidNote('a' * 121), isFalse);
      expect(MoodCheckIn.isValidNote('🎉' * 61), isFalse);
    });

    test('docId combines date and uid deterministically', () {
      expect(MoodCheckIn.docId('2026-12-27', 'kid'), '2026-12-27_kid');
    });

    test('isRough flags rainy, stormy, and tired only', () {
      expect(MoodWeather.sunny.isRough, isFalse);
      expect(MoodWeather.partlyCloudy.isRough, isFalse);
      expect(MoodWeather.rainy.isRough, isTrue);
      expect(MoodWeather.stormy.isRough, isTrue);
      expect(MoodWeather.tired.isRough, isTrue);
    });

    test('fromStored parses known values and returns null on unknown', () {
      expect(MoodWeather.fromStored('partly_cloudy'), MoodWeather.partlyCloudy);
      expect(MoodWeather.fromStored('invalid'), isNull);
      expect(MoodNeed.fromStored('space'), MoodNeed.space);
      expect(MoodNeed.fromStored('unknown'), isNull);
    });
  });

  group('MoodWeatherRepository & Family cleanup', () {
    late FakeFirebaseFirestore db;
    late FamilyRepository families;
    late MoodWeatherRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = FakeFirebaseFirestore();
      families = FamilyRepository(db);
      repo = MoodWeatherRepository(db);
      await db.doc('users/mom').set(profileDoc(name: 'Mom', role: 'parent'));
      await db.doc('users/kid').set(profileDoc(name: 'Alex', role: 'child'));
    });

    Future<String> seedFamily() async {
      final fid = (await families.createFamily(
        uid: 'mom',
        name: 'Lins',
        displayName: 'Mom',
      ) as Ok<String>).value;
      await db.doc('families/$fid/members/kid').set({
        'role': 'child',
        'displayName': 'Alex',
        'joinedAt': Timestamp.now(),
      });
      await db.doc('families/$fid').update({
        'memberIds': ['mom', 'kid'],
      });
      await db.doc('users/kid').update({'familyId': fid});
      return fid;
    }

    test(
      'saveCheckIn upserts, trims, truncates notes, and watches recent',
      () async {
        final fid = await seedFamily();
        final longNote = '  ${'a' * 150}  ';
        expect(
          await repo.saveCheckIn(
            fid: fid,
            uid: 'mom',
            date: '2026-12-27',
            mood: MoodWeather.sunny,
            need: MoodNeed.celebrate,
            note: longNote,
          ),
          isA<Ok<void>>(),
        );
        await pumpEventQueue();

        final recent = await repo
            .watchRecent(fid, sinceDate: '2026-12-21')
            .first;
        expect(recent, hasLength(1));
        expect(recent.single.mood, MoodWeather.sunny);
        expect(recent.single.need, MoodNeed.celebrate);
        expect(recent.single.note.length, MoodCheckIn.maxNoteLength);

        // Updating the same day replaces the doc rather than duplicating it.
        await repo.saveCheckIn(
          fid: fid,
          uid: 'mom',
          date: '2026-12-27',
          mood: MoodWeather.tired,
          need: MoodNeed.space,
          note: 'Long afternoon',
        );
        await pumpEventQueue();
        final updated = await repo
            .watchRecent(fid, sinceDate: '2026-12-21')
            .first;
        expect(updated, hasLength(1));
        expect(updated.single.mood, MoodWeather.tired);
        expect(updated.single.need, MoodNeed.space);
        expect(updated.single.note, 'Long afternoon');

        // Delete removes it cleanly.
        expect(
          await repo.deleteCheckIn(fid: fid, uid: 'mom', date: '2026-12-27'),
          isA<Ok<void>>(),
        );
        expect(
          await repo.watchRecent(fid, sinceDate: '2026-12-21').first,
          isEmpty,
        );
      },
    );

    test(
      'removing a member deletes their mood check-ins; dissolve deletes all',
      () async {
        final fid = await seedFamily();
        await repo.saveCheckIn(
          fid: fid,
          uid: 'mom',
          date: '2026-12-27',
          mood: MoodWeather.sunny,
        );
        await repo.saveCheckIn(
          fid: fid,
          uid: 'kid',
          date: '2026-12-27',
          mood: MoodWeather.rainy,
        );
        await pumpEventQueue();

        await families.removeMember(fid, 'mom', 'kid');
        final afterRemove = await db
            .collection('families/$fid/moodCheckIns')
            .get();
        expect([for (final d in afterRemove.docs) d['uid']], ['mom']);

        await families.leaveFamily(
          fid,
          UserProfile(
            uid: 'mom',
            displayName: 'Mom',
            role: Role.parent,
            birthYear: 1985,
            locale: 'en',
            familyId: fid,
          ),
        );
        final afterDissolve = await db
            .collection('families/$fid/moodCheckIns')
            .get();
        expect(afterDissolve.docs, isEmpty);
      },
    );
  });

  group('MoodWeatherViewModel', () {
    late FakeFirebaseFirestore db;
    late FamilyRepository families;
    late MoodWeatherRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = FakeFirebaseFirestore();
      families = FamilyRepository(db);
      repo = MoodWeatherRepository(db);
      await db.doc('users/mom').set(profileDoc(name: 'Mom', role: 'parent'));
      await db.doc('users/kid').set(profileDoc(name: 'Alex', role: 'child'));
      await db.doc('users/kid2').set(profileDoc(name: 'Mia', role: 'child'));
    });

    Future<(String, MoodWeatherViewModel)> createVm({
      required String uid,
      DateTime? fixedNow,
    }) async {
      final fid = (await families.createFamily(
        uid: 'mom',
        name: 'Lins',
        displayName: 'Mom',
      ) as Ok<String>).value;
      for (final (id, name) in [('kid', 'Alex'), ('kid2', 'Mia')]) {
        await db.doc('families/$fid/members/$id').set({
          'role': 'child',
          'displayName': name,
          'joinedAt': Timestamp.now(),
        });
        await db.doc('users/$id').update({'familyId': fid});
      }
      await db.doc('families/$fid').update({
        'memberIds': ['mom', 'kid', 'kid2'],
      });

      final session = Session(
        auth: AuthRepository(
          MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: uid)),
        ),
        profiles: ProfileRepository(db),
      );
      final vm = MoodWeatherViewModel(
        session: session,
        families: families,
        moods: repo,
        now: () => fixedNow ?? DateTime(2026, 12, 27, 10),
      );
      await pumpEventQueue();
      return (fid, vm);
    }

    test('prioritizes rough weather others (stormy > rainy > tired) and preserves need/note on quickCheckIn', () async {
      final (fid, vm) = await createVm(uid: 'mom');
      await repo.saveCheckIn(
        fid: fid,
        uid: 'kid',
        date: '2026-12-27',
        mood: MoodWeather.tired,
      );
      await repo.saveCheckIn(
        fid: fid,
        uid: 'kid2',
        date: '2026-12-27',
        mood: MoodWeather.stormy,
        need: MoodNeed.space,
      );
      await repo.saveCheckIn(
        fid: fid,
        uid: 'mom',
        date: '2026-12-26',
        mood: MoodWeather.partlyCloudy,
      );
      await pumpEventQueue();

      expect(vm.roughTodayOthers.map((e) => e.member.uid), ['kid2', 'kid']);
      expect(vm.checkedInTodayCount, 2);
      expect(vm.memberCount, 3);

      expect(
        await vm.saveToday(
          mood: MoodWeather.rainy,
          need: MoodNeed.listen,
          note: 'Busy week',
        ),
        isTrue,
      );
      await pumpEventQueue();
      expect(vm.myToday?.mood, MoodWeather.rainy);
      expect(vm.daysCheckedInLast7('mom'), 2);
      // Current user appears first in todayEntries and is excluded from roughTodayOthers.
      expect(vm.todayEntries.first.member.uid, 'mom');
      expect(vm.roughTodayOthers.map((e) => e.member.uid), ['kid2', 'kid']);

      // quickCheckIn updates mood while preserving existing need and note.
      expect(await vm.quickCheckIn(MoodWeather.sunny), isTrue);
      await pumpEventQueue();
      expect(vm.myToday?.mood, MoodWeather.sunny);
      expect(vm.myToday?.need, MoodNeed.listen);
      expect(vm.myToday?.note, 'Busy week');

      // A note the rules would reject is refused, and the saved one stays.
      expect(
        await vm.saveToday(mood: MoodWeather.sunny, note: '🎉' * 61),
        isFalse,
      );
      await pumpEventQueue();
      expect(vm.myToday?.note, 'Busy week');
    });
  });

  group('MoodWeather widgets & accessibility', () {
    Future<TestApp> seedApp({String locale = 'en'}) async {
      final db = FakeFirebaseFirestore();
      final families = FamilyRepository(db);
      final moods = MoodWeatherRepository(db);
      final today = localDate(DateTime.now());
      final yesterday = addDays(today, -1);

      await db
          .doc('users/mom')
          .set(profileDoc(name: 'Mom', role: 'parent', locale: locale));
      await db
          .doc('users/kid')
          .set(profileDoc(name: 'Alex', role: 'child', locale: locale));
      final fid = (await families.createFamily(
        uid: 'mom',
        name: 'Lins',
        displayName: 'Mom',
      ) as Ok<String>).value;
      await db.doc('families/$fid/members/kid').set({
        'role': 'child',
        'displayName': 'Alex',
        'joinedAt': Timestamp.now(),
      });
      await db.doc('families/$fid').update({
        'memberIds': ['mom', 'kid'],
      });
      await db.doc('users/kid').update({'familyId': fid});

      await moods.saveCheckIn(
        fid: fid,
        uid: 'kid',
        date: today,
        mood: MoodWeather.stormy,
        need: MoodNeed.space,
        note: 'Hard exam today',
      );
      await moods.saveCheckIn(
        fid: fid,
        uid: 'kid',
        date: yesterday,
        mood: MoodWeather.sunny,
      );
      return TestApp(signedInUid: 'mom', db: db);
    }

    testWidgets('Home quick check-in and full screen flow work end to end', (
      tester,
    ) async {
      final app = await seedApp(locale: 'en');
      await tester.pumpWidget(app.widget());
      await tester.pumpAndSettle();

      // Home displays MoodWeatherCard with Alex's stormy check-in & empathy banner.
      expect(find.byType(MoodWeatherCard), findsOneWidget);
      expect(find.byType(MoodEmpathyBanner), findsOneWidget);
      expect(find.textContaining('Alex feels Stormy'), findsOneWidget);

      // One-tap check-in directly on Home.
      await tester.ensureVisible(find.text('Sunny'));
      await tester.tap(find.text('Sunny'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 2 checked in today'), findsOneWidget);

      // Navigate to the full Mood Weather screen.
      await tester.ensureVisible(find.text('Add note & 7-day history'));
      await tester.tap(find.text('Add note & 7-day history'));
      await tester.pumpAndSettle();
      expect(find.byType(MoodWeatherScreen), findsOneWidget);

      // Select a need, add a note, and update.
      await tester.tap(find.text('Warm hug'));
      await tester.enterText(find.byType(TextField), 'Here for you tonight');
      await tester.ensureVisible(find.text('Update weather'));
      await tester.tap(find.text('Update weather'));
      await tester.pumpAndSettle();
      expect(find.text('Here for you tonight'), findsWidgets);

      // Clear today's check-in.
      await tester.ensureVisible(find.text('Clear today'));
      await tester.tap(find.text('Clear today'));
      await tester.pumpAndSettle();
      expect(find.text('1/2'), findsOneWidget);
    });

    testWidgets('a note over 120 UTF-16 units is refused, not cut', (
      tester,
    ) async {
      final app = await seedApp();
      Future<Object?> momNote() async =>
          (await app.db
                  .collectionGroup('moodCheckIns')
                  .where('uid', isEqualTo: 'mom')
                  .get())
              .docs
              .single['note'];
      await tester.pumpWidget(app.widget());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sunny'));
      await tester.tap(find.text('Sunny'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add note & 7-day history'));
      await tester.tap(find.text('Add note & 7-day history'));
      await tester.pumpAndSettle();

      Future<void> update(String note) async {
        await tester.enterText(find.byType(TextField), note);
        await tester.pump();
        await tester.ensureVisible(find.text('Update weather'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Update weather'));
        await tester.pumpAndSettle();
      }

      // 61 characters on screen, 122 UTF-16 units in the rules.
      await update('🎉' * 61);
      expect(await momNote(), '');
      expect(find.text('122/120'), findsOneWidget);
      expect(find.text('Too long. Please shorten it'), findsOneWidget);

      await update('🎉' * 60);
      expect(await momNote(), '🎉' * 60);
      expect(find.text('120/120'), findsOneWidget);
      expect(find.text('Too long. Please shorten it'), findsNothing);
    });

    for (final lang in ['en', 'zh']) {
      testWidgets(
        '$lang: Home MoodWeatherCard & MoodWeatherScreen pass 200% a11y',
        (tester) async {
          final semantics = tester.ensureSemantics();
          phoneAt200(tester);
          final app = await seedApp(locale: lang);
          await tester.pumpWidget(app.widget(locale: Locale(lang)));
          await tester.pumpAndSettle();

          expect(find.byType(MoodWeatherCard), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          // Open full MoodWeatherScreen and check 200% a11y there too.
          final openLabel = lang == 'zh'
              ? '查看详情与 7 天记录'
              : 'Open forecast & notes';
          await tester.ensureVisible(find.text(openLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(openLabel));
          await tester.pumpAndSettle();

          expect(find.byType(MoodWeatherScreen), findsOneWidget);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          // The "too long" message shows in full and is readable too.
          await tester.ensureVisible(find.byType(TextField));
          await tester.enterText(find.byType(TextField), '🎉' * 61);
          await tester.pumpAndSettle();
          final tooLong = find.text(
            lang == 'zh' ? '太长了，请删短一点' : 'Too long. Please shorten it',
          );
          await tester.ensureVisible(tooLong);
          await tester.pumpAndSettle();
          expect(
            tester.renderObject<RenderParagraph>(tooLong).didExceedMaxLines,
            isFalse,
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantics.dispose();
        },
      );
    }
  });
}
