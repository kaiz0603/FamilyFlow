import 'package:familyflow/data/repositories/content_repository.dart';
import 'package:familyflow/domain/assessment/scoring.dart';
import 'package:familyflow/domain/models/assessment.dart';
import 'package:familyflow/domain/models/challenge.dart';
import 'package:familyflow/domain/models/family.dart';
import 'package:familyflow/domain/models/sample_family.dart';
import 'package:familyflow/domain/models/user_profile.dart';
import 'package:familyflow/domain/models/weekly_wrapped.dart';
import 'package:familyflow/l10n/app_localizations.dart';
import 'package:familyflow/ui/features/sandbox/view_models/sandbox_view_model.dart';
import 'package:familyflow/ui/features/wrapped/views/weekly_wrapped_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  group('WeeklyWrappedSummary domain logic', () {
    final fixedNow = DateTime(2026, 12, 27, 15, 0);
    const family = Family(id: 'f1', name: 'Lin Home', createdBy: 'p1');
    const members = [
      Member(uid: 'p1', role: Role.parent, displayName: 'Maya'),
      Member(uid: 'c1', role: Role.child, displayName: 'Mia'),
    ];

    test(
      'summarizes thriving week with challenge, gap, trend, and activity',
      () {
        final today = localDate(fixedNow);
        final start = addDays(today, -3);
        final challenge = Challenge(
          id: 'ch1',
          adviceId: 'adv1',
          title: 'Dinner phone-free for 30 minutes',
          createdBy: 'p1',
          participants: const ['p1', 'c1', 'gone'],
          startDate: start,
          endDate: addDays(start, 6),
          finished: false,
          checkIns: {
            'p1': [start, addDays(start, 1), addDays(start, 2)],
            'c1': [start, addDays(start, 1), addDays(start, 2), today],
            'gone': [start],
          },
        );

        final assessments = [
          Assessment(
            id: 'a4',
            raterId: 'p1',
            subjectParentId: 'p1',
            perspective: Perspective.self,
            warmth: 80,
            demandingness: 60,
            style: ParentingStyle.authoritative,
            contentVersion: '1.0',
            createdAt: fixedNow.subtract(const Duration(days: 1)),
          ),
          Assessment(
            id: 'a3',
            raterId: 'c1',
            subjectParentId: 'p1',
            perspective: Perspective.childView,
            warmth: 78,
            demandingness: 88,
            style: ParentingStyle.authoritative,
            contentVersion: '1.0',
            createdAt: fixedNow.subtract(const Duration(days: 1)),
          ),
          Assessment(
            id: 'a2',
            raterId: 'c1',
            subjectParentId: 'p1',
            perspective: Perspective.childView,
            warmth: 62,
            demandingness: 86,
            style: ParentingStyle.authoritative,
            contentVersion: '1.0',
            createdAt: fixedNow.subtract(const Duration(days: 20)),
          ),
        ];

        final activity = [
          ActivityEntry(
            id: 'e1',
            type: ActivityType.assessmentDone,
            actorId: 'c1',
            createdAt: fixedNow.subtract(const Duration(days: 1)),
          ),
          ActivityEntry(
            id: 'e2',
            type: ActivityType.memberJoined,
            actorId: 'c1',
            createdAt: fixedNow.subtract(const Duration(days: 2)),
          ),
          // Outside rolling 7-day window: excluded.
          ActivityEntry(
            id: 'e3',
            type: ActivityType.challengeStarted,
            actorId: 'p1',
            createdAt: fixedNow.subtract(const Duration(days: 10)),
          ),
        ];

        final summary = buildWeeklyWrapped(
          family: family,
          members: members,
          challenge: challenge,
          assessments: assessments,
          activity: activity,
          viewerUid: 'p1',
          formerMemberLabel: 'Former member',
          now: fixedNow,
        );

        expect(summary.familyName, 'Lin Home');
        expect(summary.checkInsInWeek, 8);
        expect(summary.challengeTotalCheckIns, 8);
        expect(summary.challengePossibleCheckIns, 21);
        expect(summary.participantStats.first.uid, 'c1');
        expect(summary.participantStats.first.isTopContributor, isTrue);
        expect(summary.participantStats.last.displayName, 'Former member');
        expect(summary.assessmentsInWeek, 2);
        expect(summary.activitiesInWeek, 2);
        expect(summary.newMembersInWeek, 1);
        expect(summary.tone, WrappedTone.thriving);
        expect(summary.nextStep, WrappedNextStep.checkInChallenge);
        // Demandingness gap is +20 (large), prioritized as conversation spark.
        expect(summary.gapHighlight, isNotNull);
        expect(summary.gapHighlight!.band, GapBand.large);
        expect(summary.gapHighlight!.dimension, Dimension.demandingness);
        // Warmth rose by +16 pts for Mia since last time.
        expect(summary.trendHighlight, isNotNull);
        expect(summary.trendHighlight!.raterName, 'Mia');
        expect(summary.trendHighlight!.dimension, Dimension.warmth);
        expect(summary.trendHighlight!.delta, 16);
      },
    );

    test(
      'handles quiet week with freshStart tone and excludes stale challenges',
      () {
        final oldChallenge = Challenge(
          id: 'old',
          adviceId: 'adv1',
          title: 'Old challenge',
          createdBy: 'p1',
          participants: const ['p1'],
          startDate: '2026-12-01',
          endDate: '2026-12-07',
          finished: true,
          checkIns: const {
            'p1': ['2026-12-01'],
          },
        );

        final summary = buildWeeklyWrapped(
          family: family,
          members: members,
          challenge: oldChallenge,
          assessments: const [],
          activity: const [],
          viewerUid: 'p1',
          formerMemberLabel: 'Former member',
          now: fixedNow,
        );

        expect(summary.challenge, isNull);
        expect(summary.checkInsInWeek, 0);
        expect(summary.assessmentsInWeek, 0);
        expect(summary.activitiesInWeek, 0);
        expect(summary.hasWeeklyActivity, isFalse);
        expect(summary.tone, WrappedTone.freshStart);
        expect(summary.nextStep, WrappedNextStep.startChallenge);
      },
    );
  });

  group('SampleFamilyData & SandboxViewModel', () {
    test('generates localized EN and ZH demo data', () {
      final now = DateTime(2026, 12, 27, 18, 0);
      final en = SampleFamilyData.forLocale('en', now: now);
      final zh = SampleFamilyData.forLocale('zh', now: now);

      expect(en.family.name, 'The Lin Family');
      expect(zh.family.name, '林家小屋');
      expect(en.members, hasLength(4));
      expect(en.comparisonsFor(Role.parent), hasLength(1));
      expect(en.comparisonsFor(Role.child), hasLength(2));

      final wrapped = en.wrappedFor(
        currentChallenge: en.challenge,
        viewerUid: en.parentPersona.uid,
        formerMemberLabel: 'Former member',
      );
      expect(wrapped.tone, WrappedTone.thriving);
      expect(wrapped.checkInsInWeek, greaterThan(0));
    });

    test(
      'SandboxViewModel check-in updates live and role/locale switch works',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final vm = SandboxViewModel(
          content: ContentRepository(),
          languageCode: 'en',
          now: DateTime(2026, 12, 27, 18, 0),
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(vm.adviceLoaded, isTrue);
        expect(vm.visibleAdvice, isNotEmpty);
        expect(vm.visibleAdvice.every((a) => a.role == Role.parent), isTrue);

        final before = vm.wrappedSummary('Former member').checkInsInWeek;
        expect(vm.canCheckInToday, isTrue);
        expect(vm.checkInToday(), isTrue);
        expect(vm.checkInToday(), isFalse); // already checked in today
        expect(vm.wrappedSummary('Former member').checkInsInWeek, before + 1);

        // Switch to Teen persona.
        vm.setRole(Role.child);
        expect(vm.isParent, isFalse);
        expect(vm.comparisons, hasLength(2));
        expect(vm.visibleAdvice.every((a) => a.role == Role.child), isTrue);
        expect(vm.canCheckInToday, isTrue);

        // Switch locale to zh: preserves parent check-in and reloads Chinese advice.
        vm.updateLocale('zh');
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(vm.data.family.name, '林家小屋');
        expect(
          vm.challenge.checkedIn(SampleFamilyData.parentUid, vm.today),
          isTrue,
        );
        expect(vm.adviceLoaded, isTrue);
      },
    );
  });

  group('End-to-end widget & accessibility flows', () {
    testWidgets(
      'signed-out user explores Sample Family Sandbox across all tabs and Wrapped',
      (tester) async {
        final app = TestApp();
        await tester.pumpWidget(app.widget(locale: const Locale('en')));
        await tester.pumpAndSettle();

        // Welcome screen shows Explore Sample Family CTA.
        expect(find.text('Explore Sample Family'), findsOneWidget);
        await tester.ensureVisible(find.text('Explore Sample Family'));
        await tester.tap(find.text('Explore Sample Family'));
        await tester.pumpAndSettle();

        // Sandbox Home tab.
        expect(find.text('The Lin Family'), findsOneWidget);
        expect(find.text('Sample Family · Demo'), findsOneWidget);
        expect(find.text('Create account'), findsOneWidget);
        expect(find.text('Check in today'), findsOneWidget);

        // Interactive demo check-in updates UI live.
        await tester.scrollUntilVisible(
          find.text('Check in today'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Check in today'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Check in today'));
        await tester.pumpAndSettle();
        expect(find.text('You checked in today.'), findsOneWidget);

        // Open Weekly Wrapped from Sandbox Home and step through all 4 slides.
        await tester.scrollUntilVisible(
          find.text('Weekly Family Wrapped'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Weekly Family Wrapped'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Weekly Family Wrapped'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 4'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('2 / 4'), findsOneWidget);
        expect(find.text('Challenge spotlight'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('3 / 4'), findsOneWidget);
        expect(find.text('Understanding each other'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('4 / 4'), findsOneWidget);
        expect(find.text('Into next week'), findsOneWidget);

        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();
        expect(find.text('The Lin Family'), findsOneWidget);

        // Switch to Compare tab and toggle persona to Teen.
        await tester.tap(find.text('Compare'));
        await tester.pumpAndSettle();
        expect(find.text('Maya'), findsOneWidget);
        await tester.tap(find.text('Mia (Teen)'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('David'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('David'), findsOneWidget);

        // Switch to Advice tab and verify no Firestore Start Challenge CTA.
        await tester.tap(find.text('Advice'));
        await tester.pumpAndSettle();
        expect(find.text('All styles'), findsOneWidget);
        expect(find.text('Start as a Family Challenge'), findsNothing);
      },
    );

    testWidgets(
      'signed-in user without a family can launch Sandbox from Home and Compare',
      (tester) async {
        final app = TestApp(
          signedInUid: 'u1',
          profile: profileDoc(name: 'Alex', role: 'parent'),
        );
        await tester.pumpWidget(app.widget(locale: const Locale('en')));
        await tester.pumpAndSettle();

        expect(find.text('Preview sample family'), findsOneWidget);
        await tester.tap(find.text('Compare'));
        await tester.pumpAndSettle();
        expect(find.text('Preview sample family'), findsOneWidget);

        await tester.tap(find.text('Preview sample family'));
        await tester.pumpAndSettle();
        expect(find.text('Sample Family · Demo'), findsOneWidget);
        expect(find.text('Exit preview'), findsOneWidget);

        await tester.tap(find.text('Exit preview'));
        await tester.pumpAndSettle();
        expect(find.text('Preview sample family'), findsOneWidget);
      },
    );

    testWidgets('live family user opens Weekly Family Wrapped from Home', (
      tester,
    ) async {
      final app = TestApp(
        signedInUid: 'p1',
        profile: {
          ...profileDoc(name: 'Alice', role: 'parent'),
          'familyId': 'f1',
        },
      );
      final now = DateTime.now();
      final today = localDate(now);
      await app.db.collection('families').doc('f1').set({
        'name': 'Home Sweet Home',
        'createdBy': 'p1',
        'createdAt': now,
      });
      await app.db
          .collection('families')
          .doc('f1')
          .collection('members')
          .doc('p1')
          .set({'role': 'parent', 'displayName': 'Alice', 'joinedAt': now});
      await app.db
          .collection('families')
          .doc('f1')
          .collection('challenges')
          .doc('c1')
          .set({
            'adviceId': 'a1',
            'title': 'Share one grateful moment at dinner',
            'createdBy': 'p1',
            'participants': ['p1'],
            'startDate': today,
            'endDate': addDays(today, 6),
            'status': 'active',
            'checkIns': {
              'p1': [today],
            },
            'createdAt': now,
          });

      await tester.pumpWidget(app.widget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Weekly Family Wrapped'), 200);
      expect(find.text('Weekly Family Wrapped'), findsOneWidget);
      await tester.ensureVisible(find.text('Weekly Family Wrapped'));
      await tester.tap(find.text('Weekly Family Wrapped'));
      await tester.pumpAndSettle();

      expect(find.text('Weekly Wrapped'), findsOneWidget);
      expect(find.text('Home Sweet Home'), findsOneWidget);
      expect(find.text('1 / 4'), findsOneWidget);
    });

    for (final locale in [const Locale('en'), const Locale('zh')]) {
      testWidgets(
        'Sandbox and Weekly Wrapped do not overflow at 200% text (${locale.languageCode})',
        (tester) async {
          phoneAt200(tester);
          final app = TestApp();
          await tester.pumpWidget(app.widget(locale: locale));
          await tester.pumpAndSettle();

          final l = AppLocalizations.of(
            tester.element(find.byType(Scaffold).first),
          );
          await tester.ensureVisible(find.text(l.sandboxEntryWelcome));
          await tester.tap(find.text(l.sandboxEntryWelcome));
          await tester.pumpAndSettle();

          // Home tab at 200%.
          expect(find.text(l.sandboxBannerBadge), findsOneWidget);

          // Open Weekly Wrapped and step through all 4 slides at 200%.
          await tester.scrollUntilVisible(
            find.text(l.wrappedCardTitle),
            250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(find.text(l.wrappedCardTitle));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.wrappedCardTitle));
          await tester.pumpAndSettle();
          expect(find.byType(WeeklyWrappedStoryView), findsOneWidget);

          for (var i = 0; i < 3; i++) {
            await tester.tap(find.text(l.wrappedNext));
            await tester.pumpAndSettle();
          }
          await tester.tap(find.text(l.wrappedDone));
          await tester.pumpAndSettle();

          // Compare & Advice tabs at 200%.
          await tester.tap(find.text(l.tabCompare));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.tabAdvice));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
