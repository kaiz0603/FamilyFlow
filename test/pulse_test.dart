import 'package:familyflow/data/repositories/assessment_repository.dart';
import 'package:familyflow/domain/assessment/pulse.dart';
import 'package:familyflow/domain/models/assessment.dart';
import 'package:familyflow/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'compare_test.dart' show addAssessment, seedFamily;
import 'helpers.dart';

Assessment a(
  String id, {
  String rater = 'kai',
  String subject = 'mom',
  String version = '1.1',
}) => Assessment(
  id: id,
  raterId: rater,
  subjectParentId: subject,
  perspective: Perspective.childView,
  warmth: 50,
  demandingness: 50,
  style: ParentingStyle.authoritative,
  contentVersion: version,
  createdAt: DateTime(2026),
);

/// Opens Home and scrolls to the Assessment card.
Future<void> openHome(
  WidgetTester tester,
  TestApp app,
  String uid, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(app.widget(locale: locale));
  await tester.pumpAndSettle();
  final l = lookupAppLocalizations(locale);
  final title = find.text(uid == 'mom' ? l.selfCheckTitle : l.rateParentsTitle);
  await tester.scrollUntilVisible(title, 200);
  await tester.ensureVisible(title);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('day 29 is not due, day 30 is, whatever the time of day', () {
    final last = DateTime(2026, 12, 2, 23, 50);
    expect(isPulseDue(last, DateTime(2026, 12, 31, 23, 59)), isFalse);
    expect(isPulseDue(last, DateTime(2027, 1, 1, 0, 5)), isTrue);
    expect(calendarDaysBetween(last, DateTime(2027, 1, 1, 0, 5)), 30);
  });

  // Only bites where March 8 2026 has a clock change: CI runs this file in
  // New York time.
  test('a clock change does not shift the count', () {
    expect(calendarDaysBetween(DateTime(2026, 3), DateTime(2026, 3, 31)), 30);
  });

  test('a last Assessment in the future is not due', () {
    expect(isPulseDue(DateTime(2027, 3), DateTime(2027)), isFalse);
  });

  test('previous: same Rater, Subject and major version, newest first', () {
    final all = [
      a('other-rater', rater: 'mia'),
      a('other-subject', subject: 'dad'),
      a('other-major', version: '2.0'),
      a('newest', version: '1.0'),
      a('older'),
    ];
    Assessment? find(List<Assessment> list) => previousComparable(
      list,
      raterId: 'kai',
      subjectParentId: 'mom',
      contentVersion: '1.1',
    );
    expect(find(all)!.id, 'newest');
    expect(find(all.take(3).toList()), isNull);
    expect(find(const []), isNull);
  });

  group('Home row', () {
    late FakeFirebaseFirestore db;

    setUp(() async {
      db = FakeFirebaseFirestore();
      await seedFamily(db);
      await db.doc('families/f1/members/dad').set({
        'role': 'parent',
        'displayName': 'Dad',
      });
    });

    DateTime daysAgo(int n) {
      final t = DateTime.now();
      return DateTime(t.year, t.month, t.day - n, 12);
    }

    /// Painted in the theme's primary colour, not the tonal one.
    bool emphasised(WidgetTester t, Finder button) {
      final material = find.descendant(
        of: button,
        matching: find.byType(Material),
      );
      return t.widget<Material>(material.first).color ==
          Theme.of(t.element(button)).colorScheme.primary;
    }

    testWidgets('a parent who is due', (tester) async {
      await addAssessment(db, rater: 'mom', w: 60, d: 60, at: daysAgo(32));
      await openHome(tester, TestApp(signedInUid: 'mom', db: db), 'mom');
      expect(
        find.text('Last time was 32 days ago. See what changed'),
        findsOneWidget,
      );
      expect(find.textContaining('Last: '), findsNothing);
      expect(
        emphasised(tester, find.widgetWithText(FilledButton, 'Retake')),
        isTrue,
      );
    });

    testWidgets('a parent who is not due yet', (tester) async {
      await addAssessment(db, rater: 'mom', w: 60, d: 60, at: daysAgo(29));
      await openHome(tester, TestApp(signedInUid: 'mom', db: db), 'mom');
      expect(find.textContaining('Last: '), findsOneWidget);
      expect(find.textContaining('See what changed'), findsNothing);
      expect(
        emphasised(tester, find.widgetWithText(FilledButton, 'Retake')),
        isFalse,
      );
    });

    testWidgets('a parent who never did one', (tester) async {
      await openHome(tester, TestApp(signedInUid: 'mom', db: db), 'mom');
      expect(find.text('Not done yet'), findsOneWidget);
      expect(find.textContaining('See what changed'), findsNothing);
    });

    testWidgets('a child with one parent due and one never rated', (
      tester,
    ) async {
      await addAssessment(db, rater: 'kai', w: 60, d: 60, at: daysAgo(30));
      await openHome(tester, TestApp(signedInUid: 'kai', db: db), 'kai');
      expect(
        find.text('Last time was 30 days ago. See what changed'),
        findsOneWidget,
      );
      expect(find.text('Not rated yet'), findsOneWidget);
      expect(
        emphasised(tester, find.widgetWithText(FilledButton, 'Retake')),
        isTrue,
      );
      expect(
        emphasised(tester, find.widgetWithText(FilledButton, 'Rate')),
        isFalse,
      );
    });

    testWidgets('zh, 200%: a child with one of two rated parents due', (
      tester,
    ) async {
      phoneAt200(tester);
      await addAssessment(db, rater: 'kai', w: 60, d: 60, at: daysAgo(32));
      await addAssessment(
        db,
        rater: 'kai',
        subject: 'dad',
        w: 60,
        d: 60,
        at: daysAgo(3),
      );
      await openHome(
        tester,
        TestApp(signedInUid: 'kai', db: db),
        'kai',
        locale: const Locale('zh'),
      );
      expect(find.text('上次测评是 32 天前，看看有没有变化'), findsOneWidget);
      expect(find.textContaining('上次：'), findsOneWidget);
      final buttons = find.widgetWithText(FilledButton, '重新测评');
      expect(buttons, findsNWidgets(2));
      expect([
        for (var i = 0; i < 2; i++) emphasised(tester, buttons.at(i)),
      ], unorderedEquals([true, false]));
    });
  });

  group('Result card', () {
    late FakeFirebaseFirestore db;

    setUp(() async {
      db = FakeFirebaseFirestore();
      await seedFamily(db);
    });

    /// Submits a finished draft about Mom that scores 50 / 50.
    Future<void> openResult(
      WidgetTester tester,
      String uid, {
      Locale locale = const Locale('en'),
    }) async {
      final l = lookupAppLocalizations(locale);
      final app = TestApp(signedInUid: uid, db: db); // resets the preferences
      await AssessmentRepository(db).saveDraft(uid, 'mom', {
        for (final d in ['w', 'd'])
          for (var i = 1; i <= 12; i++) '$d${'$i'.padLeft(2, '0')}': 3,
      });
      await openHome(tester, app, uid, locale: locale);
      final open = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            [l.retake, uid == 'mom' ? l.takeIt : l.rateAction].contains(w.data),
      );
      for (final f in [
        open,
        find.text(l.resumeAssessment),
        find.text(l.seeResult),
      ]) {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('a parent: higher, and 9 points is about the same', (
      tester,
    ) async {
      final last = DateTime(2026, 11, 30);
      await addAssessment(db, rater: 'mom', w: 35, d: 41, at: last);
      await openResult(tester, 'mom');
      expect(find.text('Since last time (Nov 30, 2026)'), findsOneWidget);
      expect(
        find.text('Warmth: higher than last time (35 → 50)'),
        findsOneWidget,
      );
      expect(find.text('Demandingness: about the same'), findsOneWidget);
    });

    testWidgets('zh, 200%: a child: lower, and 10 points is higher', (
      tester,
    ) async {
      phoneAt200(tester);
      final last = DateTime(2026, 11, 30);
      await addAssessment(db, rater: 'kai', w: 80, d: 40, at: last);
      await openResult(tester, 'kai', locale: const Locale('zh'));
      final title = find.text('和上次相比（2026年11月30日）');
      await tester.scrollUntilVisible(title, 200);
      expect(title, findsOneWidget);
      expect(find.text('温暖回应：比上次低（80 → 50）'), findsOneWidget);
      expect(find.text('规则要求：比上次高（40 → 50）'), findsOneWidget);
    });

    testWidgets('a first Assessment has no card', (tester) async {
      await openResult(tester, 'mom');
      expect(find.text('Warmth'), findsOneWidget);
      expect(find.textContaining('Since last time'), findsNothing);
    });

    testWidgets('another major version has no card', (tester) async {
      await addAssessment(
        db,
        rater: 'mom',
        w: 35,
        d: 41,
        version: '2.0',
        at: DateTime(2026, 11, 30),
      );
      await openResult(tester, 'mom');
      expect(find.text('Warmth'), findsOneWidget);
      expect(find.textContaining('Since last time'), findsNothing);
    });
  });
}
