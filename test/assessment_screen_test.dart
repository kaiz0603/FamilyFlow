import 'package:familyflow/app/router.dart';
import 'package:familyflow/data/repositories/assessment_repository.dart';
import 'package:familyflow/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'compare_test.dart' show seedFamily;
import 'helpers.dart';

/// The last question, where "Back" and "See my result" share the bottom row.
Future<void> openLastQuestion(
  WidgetTester tester,
  Size size, {
  required double textScale,
}) async {
  final l = lookupAppLocalizations(const Locale('en'));
  final db = FakeFirebaseFirestore();
  await seedFamily(db);
  final app = TestApp(signedInUid: 'mom', db: db); // resets the preferences
  await AssessmentRepository(db).saveDraft('mom', 'mom', {
    for (final d in ['w', 'd'])
      for (var i = 1; i <= 12; i++) '$d${'$i'.padLeft(2, '0')}': 3,
  });
  await tester.pumpWidget(app.widget(locale: const Locale('en')));
  await tester.pumpAndSettle();
  tester
      .element(find.byType(NavigationDestination).first)
      .push(Routes.assessment('mom', 'Mom'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(l.resumeAssessment));
  await tester.pumpAndSettle();

  // Sized only now, so that only this screen is under test.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpAndSettle();
}

Finder button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.bySubtype<ButtonStyleButton>(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l = lookupAppLocalizations(const Locale('en'));

  // The app's own font: the test font's glyph widths would not tell us
  // whether the real labels fit.
  setUpAll(() async {
    final font = FontLoader('PlusJakartaSans');
    for (final weight in [400, 500, 600, 700]) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
    }
    await font.load();
  });

  for (final size in const [Size(360, 800), Size(320, 640)]) {
    testWidgets('200% text, ${size.width.toInt()} dp: both buttons fit', (
      tester,
    ) async {
      await openLastQuestion(tester, size, textScale: 2); // overflow fails
      for (final label in [l.previousQuestion, l.seeResult]) {
        final rect = tester.getRect(button(label));
        expect(rect.left, greaterThanOrEqualTo(0), reason: label);
        expect(rect.right, lessThanOrEqualTo(size.width), reason: label);
        expect(rect.bottom, lessThanOrEqualTo(size.height), reason: label);
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
    });
  }

  testWidgets('normal text: one row, Back left and result right', (
    tester,
  ) async {
    await openLastQuestion(tester, const Size(360, 800), textScale: 1);
    final back = tester.getRect(button(l.previousQuestion));
    final result = tester.getRect(button(l.seeResult));
    expect(back.left, 20);
    expect(result.right, 340);
    expect(back.center.dy, result.center.dy);
  });
}
