import 'package:familyflow/utils/result.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show addAssessment, seedFamily;
import 'helpers.dart';

const notice = "Your messages are sent to Google's Gemini service";

void main() {
  late FakeFirebaseFirestore db;

  setUp(() async {
    db = FakeFirebaseFirestore();
    await seedFamily(db);
  });

  Future<TestApp> home(
    WidgetTester tester,
    String uid, {
    String lang = 'en',
  }) async {
    final app = TestApp(signedInUid: uid, db: db);
    await tester.pumpWidget(app.widget(locale: Locale(lang)));
    await tester.pumpAndSettle();
    return app;
  }

  /// Scrolls [f] to the top of its list (clear of the navigation bar) and taps it.
  Future<void> tapInList(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(f, 300);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> openChat(
    WidgetTester tester, [
    String title = 'Talk it through',
  ]) => tapInList(tester, find.text(title));

  Future<void> say(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
  }

  testWidgets('an adult opens the chat from Home and gets a reply', (
    tester,
  ) async {
    final app = await home(tester, 'mom');
    app.assistant.chunks = ['Have you ', 'asked him?'];
    await openChat(tester);
    expect(find.textContaining(notice), findsOneWidget);
    await say(tester, 'My son ignores me');
    expect(find.text('My son ignores me'), findsOneWidget);
    expect(find.text('Have you asked him?'), findsOneWidget);
  });

  testWidgets('an error shows its message and Retry answers', (tester) async {
    final app = await home(tester, 'mom');
    app.assistant.error = const AppException(AppError.assistantBusy);
    await openChat(tester);
    await say(tester, 'hello');
    expect(find.textContaining('busy right now'), findsOneWidget);
    app.assistant.error = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.textContaining('busy right now'), findsNothing);
    expect(find.text('OK'), findsOneWidget);
  });

  testWidgets('clear asks first, then empties the chat', (tester) async {
    await home(tester, 'mom');
    await openChat(tester);
    await say(tester, 'hello');
    await tester.tap(find.byTooltip('Clear conversation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsNothing);
  });

  testWidgets('a Child under 18 sees why there is no chat', (tester) async {
    await home(tester, 'kai');
    await tester.scrollUntilVisible(find.text('Talk it through'), 300);
    expect(
      find.text('The Assistant is for users 18 and over.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Talk it through'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('zh entry and notice', (tester) async {
    await home(tester, 'mom', lang: 'zh');
    await openChat(tester, '聊一聊');
    expect(find.textContaining('Gemini'), findsOneWidget);
  });

  testWidgets('Compare opens the chat about one Child', (tester) async {
    await addAssessment(db, rater: 'mom', w: 70, d: 60, at: DateTime(2026));
    await addAssessment(db, rater: 'kai', w: 30, d: 80, at: DateTime(2026));
    final app = await home(tester, 'mom');
    await tester.tap(find.widgetWithText(NavigationDestination, 'Compare'));
    await tester.pumpAndSettle();
    await tapInList(tester, find.text('Ask the Assistant · Kai'));
    await say(tester, 'hi');
    expect(
      app.assistant.calls.single.systemInstruction,
      contains('wants to talk about: your child 1'),
    );
  });

  testWidgets('signing out leaves no conversation on the phone', (
    tester,
  ) async {
    final app = await home(tester, 'mom');
    await openChat(tester);
    await say(tester, 'hello');
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys().where((k) => k.startsWith('assistant:')),
      isNotEmpty,
    );
    await app.auth.signOut();
    await tester.pumpAndSettle();
    expect(prefs.getKeys().where((k) => k.startsWith('assistant:')), isEmpty);
  });

  for (final lang in ['en', 'zh']) {
    testWidgets('$lang: long reply at 200% text fits', (tester) async {
      final semantics = tester.ensureSemantics();
      phoneAt200(tester);
      final app = await home(tester, 'mom', lang: lang);
      app.assistant.chunks = ['word ' * 120];
      await openChat(tester, lang == 'en' ? 'Talk it through' : '聊一聊');
      await say(tester, 'hi');
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  tearDown(() => SharedPreferences.setMockInitialValues({}));
}
