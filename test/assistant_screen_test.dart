import 'package:familyflow/app/router.dart';
import 'package:familyflow/utils/result.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'compare_test.dart' show addAssessment, seedFamily;
import 'helpers.dart';

const notice = "to Google's Gemini service, which may use them";
const sampleCoachReplyEn = '''
It makes sense you feel frustrated when dinner gets cold.
[[SAY_IT_BETTER]]
original: Why are you still on your phone?!
warmer: Dinner is ready in five minutes—want to wrap up that round?
perspective: A brief heads-up feels respectful instead of sudden.
[[/SAY_IT_BETTER]]
[[CHALLENGE]]
id: p-authoritarian-screens-3
title: Give a five-minute warning before asking your child off a screen.
reason: Predictable transitions cut down arguments.
[[/CHALLENGE]]
''';
const sampleCoachReplyZh = '''
饭菜凉了心里着急很正常，我们可以换个更容易听进去的开头。
[[SAY_IT_BETTER]]
original: 你怎么又一直在玩手机！
warmer: 还有五分钟开饭啦，你先把这一局收个尾好吗？
perspective: 提前给个缓冲时间，孩子会觉得被尊重，而不是突然被打断。
[[/SAY_IT_BETTER]]
[[CHALLENGE]]
id: p-authoritarian-screens-3
title: 这周每次需要放下屏幕前，提前五分钟温柔提醒。
reason: 可预期的过渡能明显减少拉扯和冲突。
[[/CHALLENGE]]
''';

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

  testWidgets(
    'Say It Better rehearsal mode renders comparison card and copies',
    (tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final app = await home(tester, 'mom');
      app.assistant.chunks = [sampleCoachReplyEn];
      await openChat(tester);

      // Toggle Say It Better rehearsal mode from quick-action pills.
      await tester.tap(find.text('Say It Better'));
      await tester.pumpAndSettle();
      expect(
        find.text('Say It Better · Draft what you want to say'),
        findsOneWidget,
      );

      await say(tester, 'Why are you still on your phone?!');
      expect(
        app.assistant.calls.single.systemInstruction,
        contains('Say It Better rehearsal'),
      );
      expect(find.text('Before'), findsOneWidget);
      expect(find.text('Try saying'), findsOneWidget);
      expect(find.text('How they may hear it'), findsOneWidget);
      expect(
        find.text(
          'Dinner is ready in five minutes—want to wrap up that round?',
        ),
        findsOneWidget,
      );

      // Copy warmer phrase button works and flips label to Copied.
      final copyBtn = find.text('Copy');
      await tester.ensureVisible(copyBtn);
      await tester.pumpAndSettle();
      await tester.tap(copyBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        copiedText,
        'Dinner is ready in five minutes—want to wrap up that round?',
      );
      expect(find.text('Copied'), findsOneWidget);
      // Let the 2s reset timer finish cleanly before test teardown.
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets(
    'inline Challenge card launches StartChallengeScreen with title',
    (tester) async {
      final app = await home(tester, 'mom');
      app.assistant.chunks = [sampleCoachReplyEn];
      await openChat(tester);

      // Tap the 7-day challenge quick-action pill directly.
      await tester.tap(find.text('7-day challenge'));
      await tester.pumpAndSettle();

      expect(find.text('7-Day Challenge'), findsOneWidget);
      expect(find.text('Screens'), findsOneWidget);
      final startBtn = find.text('Start as a Family Challenge');
      await tester.ensureVisible(startBtn);
      await tester.tap(startBtn);
      await tester.pumpAndSettle();

      expect(find.text('New Challenge'), findsOneWidget);
      expect(
        find.text(
          'Give a five-minute warning before asking your child off a screen.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'inline Challenge card hides Family CTA when user has no Family',
    (tester) async {
      final soloDb = FakeFirebaseFirestore();
      final app = TestApp(
        signedInUid: 'solo',
        profile: profileDoc(name: 'Solo'),
        db: soloDb,
      );
      app.assistant.chunks = [sampleCoachReplyEn];
      await tester.pumpWidget(app.widget(locale: const Locale('en')));
      await tester.pumpAndSettle();

      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(Routes.assistant());
      await tester.pumpAndSettle();
      await say(tester, 'Help with screen time');
      expect(find.text('7-Day Challenge'), findsOneWidget);
      expect(find.text('Start as a Family Challenge'), findsNothing);
      expect(find.textContaining('join a Family'), findsOneWidget);
    },
  );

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

    testWidgets(
      '$lang: Say It Better + inline Challenge cards pass 200% a11y',
      (tester) async {
        final semantics = tester.ensureSemantics();
        phoneAt200(tester);
        final app = await home(tester, 'mom', lang: lang);
        app.assistant.chunks = [
          lang == 'en' ? sampleCoachReplyEn : sampleCoachReplyZh,
        ];
        await openChat(tester, lang == 'en' ? 'Talk it through' : '聊一聊');
        await say(
          tester,
          lang == 'en' ? 'Why are you still on your phone?!' : '你怎么又一直在玩手机！',
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      },
    );
  }

  tearDown(() => SharedPreferences.setMockInitialValues({}));
}
