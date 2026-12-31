import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familyflow/data/repositories/content_repository.dart';
import 'package:familyflow/data/repositories/family_repository.dart';
import 'package:familyflow/domain/models/talk_deck.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'compare_test.dart' show addAssessment, seedFamily;
import 'helpers.dart';

void main() {
  group('Talk Deck content & domain', () {
    test('en and zh decks ship 16 aligned cards across all 4 themes', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final content = ContentRepository();
      final en = await content.talkDeck('en');
      final zh = await content.talkDeck('zh');

      expect(en.cards.length, 16);
      expect(zh.cards.length, 16);
      expect(en.cards.map((c) => c.id), zh.cards.map((c) => c.id));
      for (final theme in TalkTheme.values) {
        expect(en.cards.where((c) => c.theme == theme).length, 4);
      }
      for (final c in [...en.cards, ...zh.cards]) {
        expect(c.prompt.trim(), isNotEmpty);
        expect(c.parentTip.trim(), isNotEmpty);
        expect(c.childStarter.trim(), isNotEmpty);
      }
    });

    test('recommendedThemeForGap picks the larger gap or appreciation', () {
      expect(
        recommendedThemeForGap((warmth: -25, demandingness: 5)),
        TalkTheme.warmth,
      );
      expect(
        recommendedThemeForGap((warmth: 4, demandingness: 22)),
        TalkTheme.boundaries,
      );
      expect(
        recommendedThemeForGap((warmth: 3, demandingness: -5)),
        TalkTheme.appreciation,
      );
    });
  });

  group('TalkDeckScreen mutual-reveal flow', () {
    testWidgets(
      'sealing hides until a second member answers, then reveals both',
      (tester) async {
        final app = TestApp(signedInUid: 'mom');
        await seedFamily(app.db);

        // Kai has already sealed an answer on card w1.
        await app.db.doc('families/f1/talkRounds/r1').set({
          'cardId': 'w1',
          'startedBy': 'kai',
          'responses': {'kai': 'When we talked in the car after soccer.'},
          'createdAt': Timestamp.now(),
        });

        await tester.pumpWidget(app.widget(locale: const Locale('en')));
        await tester.pumpAndSettle();

        // Home card shows waiting status and opens Talk Deck.
        await tester.scrollUntilVisible(
          find.text("Tonight's Talk Card"),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text("Tonight's Talk Card"));
        await tester.pumpAndSettle();
        expect(find.text("Tonight's Talk Card"), findsOneWidget);
        expect(find.text('1 sealed · Add yours to reveal'), findsOneWidget);
        await tester.tap(find.text("Tonight's Talk Card"));
        await tester.pumpAndSettle();

        // Kai's answer MUST remain hidden before Mom seals hers.
        expect(
          find.text('When we talked in the car after soccer.'),
          findsNothing,
        );
        expect(
          find.textContaining('1 family member has already sealed'),
          findsOneWidget,
        );

        // Flip the card to see tips and tap starter to prefill.
        await tester.tap(find.text('Flip for tips'));
        await tester.pumpAndSettle();
        expect(find.text('Listening tip for parents'), findsOneWidget);
        await tester.tap(find.textContaining('I felt really heard this week'));
        await tester.pumpAndSettle();

        // Seal Mom's reflection -> triggers Mutual Reveal!
        await tester.enterText(
          find.byType(TextField),
          'Hearing you share your plans at dinner meant a lot.',
        );
        await tester.pump();
        await tester.tap(find.text('Seal my thought'));
        await tester.pumpAndSettle();

        expect(find.text('Revealed together'), findsOneWidget);
        expect(
          find.text('When we talked in the car after soccer.'),
          findsOneWidget,
        );
        expect(
          find.text('Hearing you share your plans at dinner meant a lot.'),
          findsOneWidget,
        );

        // Drawing another card starts a fresh unsealed round.
        await tester.scrollUntilVisible(
          find.text('Draw another card'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Draw another card'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Draw another card'));
        await tester.pumpAndSettle();
        expect(find.text('Revealed together'), findsNothing);
        expect(find.text('Seal my thought'), findsOneWidget);
      },
    );

    testWidgets('a revealed round still reads well as Members go', (
      tester,
    ) async {
      final app = TestApp(signedInUid: 'mom');
      await seedFamily(app.db);
      await app.db.doc('families/f1/talkRounds/r1').set({
        'cardId': 'w1',
        'startedBy': 'kai',
        'responses': {'mom': 'From Mom', 'kai': 'From Kai', 'mia': 'From Mia'},
        'createdAt': Timestamp.now(),
      });
      await tester.pumpWidget(app.widget(locale: const Locale('en')));
      await tester.pumpAndSettle();
      final entry = find.text("Tonight's Talk Card");
      await tester.scrollUntilVisible(
        entry,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.text('From Kai'), findsOneWidget);

      // Two answers left: still revealed, without Kai or a "former member" row.
      final families = FamilyRepository(app.db);
      await families.removeMember('f1', 'mom', 'kai');
      await tester.pumpAndSettle();
      expect(find.text('Revealed together'), findsOneWidget);
      expect(find.text('From Mia'), findsOneWidget);
      expect(find.text('From Kai'), findsNothing);
      expect(find.textContaining('Former member'), findsNothing);

      // One left: sealed again, waiting for somebody else to answer.
      await families.removeMember('f1', 'mom', 'mia');
      await tester.pumpAndSettle();
      expect(find.text('Revealed together'), findsNothing);
      expect(find.text('Your thought is sealed'), findsOneWidget);
      expect(find.text('From Mom'), findsOneWidget);
    });

    testWidgets(
      '14-year-old child can open a gap-matched Talk Card from Compare',
      (tester) async {
        final app = TestApp(signedInUid: 'kai');
        await seedFamily(app.db);
        await addAssessment(
          app.db,
          rater: 'mom',
          w: 85,
          d: 60,
          at: DateTime(2026),
        );
        await addAssessment(
          app.db,
          rater: 'kai',
          w: 50,
          d: 62,
          at: DateTime(2026),
        );

        await tester.pumpWidget(app.widget(locale: const Locale('en')));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(NavigationDestination).at(1));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(find.text('Try a Talk Card'), 200);
        await tester.ensureVisible(find.text('Try a Talk Card'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Try a Talk Card'));
        await tester.pumpAndSettle();

        expect(find.text("Tonight's Talk Card"), findsOneWidget);
        expect(find.text('Seal my thought'), findsOneWidget);
      },
    );

    for (final lang in ['en', 'zh']) {
      testWidgets('$lang: TalkDeckScreen passes a11y guidelines at 200% text', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        phoneAt200(tester);
        final app = TestApp(signedInUid: 'mom');
        await seedFamily(app.db);

        await tester.pumpWidget(app.widget(locale: Locale(lang)));
        await tester.pumpAndSettle();
        final entry = lang == 'zh' ? '今晚聊一句' : "Tonight's Talk Card";
        await tester.scrollUntilVisible(find.text(entry), 200);
        await tester.ensureVisible(find.text(entry));
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  });
}
