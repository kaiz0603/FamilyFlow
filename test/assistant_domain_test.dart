import 'package:familyflow/domain/assessment/compare.dart';
import 'package:familyflow/domain/assistant/assistant_context.dart';
import 'package:familyflow/domain/assistant/chat_message.dart';
import 'package:familyflow/domain/assistant/coach_cards.dart';
import 'package:familyflow/domain/models/assessment.dart';
import 'package:familyflow/domain/models/challenge.dart';
import 'package:familyflow/domain/models/family.dart';
import 'package:familyflow/domain/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

const mom = Member(uid: 'mom', role: Role.parent, displayName: 'Mom');
const dad = Member(uid: 'dad', role: Role.parent, displayName: 'Dad');
const kai = Member(uid: 'kai', role: Role.child, displayName: 'Kai');
const mia = Member(uid: 'mia', role: Role.child, displayName: 'Mia');

Assessment a(
  String rater,
  String subject,
  int w,
  int d,
  ParentingStyle style, {
  bool self = false,
}) => Assessment(
  id: '$rater-$subject',
  raterId: rater,
  subjectParentId: subject,
  perspective: self ? Perspective.self : Perspective.childView,
  warmth: w,
  demandingness: d,
  style: style,
  contentVersion: '1.0',
  createdAt: DateTime(2026),
);

final momSelf = a('mom', 'mom', 70, 40, ParentingStyle.permissive, self: true);
final kaiView = a('kai', 'mom', 45, 80, ParentingStyle.authoritarian);

void main() {
  test('Assistant opens only when the user is certainly 18', () {
    expect(assistantAllowed(2007, 2026), isTrue);
    expect(assistantAllowed(2008, 2026), isFalse);
    expect(assistantAllowed(1980), isTrue);
  });

  test('Parent context labels children, gives scores and no names', () {
    final card = ParentComparison(
      parent: mom,
      self: momSelf,
      views: [(child: kai, view: kaiView)],
      history: [momSelf, kaiView],
    );
    final text = buildAssistantContext(
      role: Role.parent,
      viewerUid: 'mom',
      cards: [card],
      children: const [kai, mia],
      locale: 'en',
    );
    expect(text, contains('your child 1'));
    expect(text, contains('your child 2'));
    expect(text, contains('70'));
    expect(text, contains('Permissive'));
    expect(text, contains('Authoritarian'));
    expect(text, contains('large difference')); // warmth gap -25
    expect(text, contains('no assessment yet')); // Mia has no view
    for (final name in ['Mom', 'Kai', 'Mia']) {
      expect(text, isNot(contains(name)));
    }
  });

  test('Child context has one label per Parent, missing Self is stated', () {
    final momCard = ParentComparison(
      parent: mom,
      self: momSelf,
      views: [(child: kai, view: kaiView)],
      history: [momSelf, kaiView],
    );
    final dadView = a('kai', 'dad', 60, 60, ParentingStyle.authoritative);
    final dadCard = ParentComparison(
      parent: dad,
      self: null,
      views: [(child: kai, view: dadView)],
      history: [dadView],
    );
    final text = buildAssistantContext(
      role: Role.child,
      viewerUid: 'kai',
      cards: [momCard, dadCard],
      children: const [kai],
      locale: 'en',
    );
    expect(text, contains('your parent 1'));
    expect(text, contains('your parent 2'));
    expect(text, contains('no assessment yet'));
    expect(text, contains('Authoritative'));
    expect(text, isNot(contains('Dad')));
  });

  test('zh context uses zh labels and a focus line', () {
    final card = ParentComparison(
      parent: mom,
      self: momSelf,
      views: [(child: kai, view: kaiView)],
      history: [momSelf, kaiView],
    );
    final text = buildAssistantContext(
      role: Role.parent,
      viewerUid: 'mom',
      cards: [card],
      children: const [kai, mia],
      locale: 'zh',
      focusIndex: 2,
    );
    expect(text, contains('你的孩子 1'));
    expect(text, contains('宽松溺爱型'));
    expect(text, contains('想聊的是：你的孩子 2'));
  });

  test('en focus line names the label', () {
    final text = buildAssistantContext(
      role: Role.parent,
      viewerUid: 'mom',
      cards: const [],
      children: const [kai, mia],
      locale: 'en',
      focusIndex: 2,
    );
    expect(text, contains('wants to talk about: your child 2'));
  });

  test('the active Challenge and own check-ins are in the context', () {
    final text = buildAssistantContext(
      role: Role.parent,
      viewerUid: 'mom',
      cards: const [],
      children: const [kai],
      locale: 'en',
      challenge: const Challenge(
        id: 'c1',
        adviceId: 'a1',
        title: 'Ten minutes of talk',
        createdBy: 'mom',
        participants: ['mom', 'kai'],
        startDate: '2026-12-01',
        endDate: '2026-12-07',
        finished: false,
        checkIns: {
          'mom': ['2026-12-01', '2026-12-02'],
        },
      ),
    );
    expect(text, contains('Ten minutes of talk'));
    expect(text, contains('2 of 7'));
  });

  test('a Parent without Children is told so, in both languages', () {
    for (final (locale, words) in [
      ('en', 'no children in the family yet'),
      ('zh', '家庭里还没有孩子'),
    ]) {
      final text = buildAssistantContext(
        role: Role.parent,
        viewerUid: 'mom',
        cards: const [],
        children: const [],
        locale: locale,
      );
      expect(text, contains(words));
      expect(text, isNot(contains(locale == 'en' ? 'your child' : '你的孩子')));
    }
  });

  test('ChatMessage survives JSON', () {
    const m = ChatMessage(fromUser: true, text: 'hi');
    expect(ChatMessage.fromJson(m.toJson()), m);
  });

  group('parseCoachReply', () {
    test('plain prose parses as a single prose segment', () {
      expect(parseCoachReply('Try asking how their day went.'), [
        const CoachProseSegment('Try asking how their day went.'),
      ]);
    });

    test('parses Say It Better card with surrounding prose and quotes', () {
      const raw = '''
Here is a gentler way to open that conversation:
[[SAY_IT_BETTER]]
original: "Why are you still on your phone?!"
warmer: "Dinner is ready in five minutes—want to wrap up that round?"
perspective: A heads-up feels like teamwork instead of an ambush.
[[/SAY_IT_BETTER]]
How does that sound?
''';
      expect(parseCoachReply(raw), [
        const CoachProseSegment(
          'Here is a gentler way to open that conversation:',
        ),
        const SayItBetterSegment(
          original: 'Why are you still on your phone?!',
          warmer: 'Dinner is ready in five minutes—want to wrap up that round?',
          perspective: 'A heads-up feels like teamwork instead of an ambush.',
        ),
        const CoachProseSegment('How does that sound?'),
      ]);
    });

    test(
      'parses Chinese field aliases in Say It Better and Challenge cards',
      () {
        const raw = '''
[[SAY_IT_BETTER]]
原话：「你怎么又考这么差！」
温和说法：「这次分数让你有点沮丧吧？我们一起看看哪块最卡。」
对方感受：先接住情绪，孩子更容易愿意一起想办法。
[[/SAY_IT_BETTER]]
[[CHALLENGE]]
id: p-authoritarian-study-1
挑战：这周每次聊成绩前，先肯定一个做得好的地方。
理由：孩子感受到努力被看见，会更有动力调整方法。
[[/CHALLENGE]]
''';
        expect(parseCoachReply(raw), [
          const SayItBetterSegment(
            original: '你怎么又考这么差！',
            warmer: '这次分数让你有点沮丧吧？我们一起看看哪块最卡。',
            perspective: '先接住情绪，孩子更容易愿意一起想办法。',
          ),
          const ChallengeSuggestionSegment(
            adviceId: 'p-authoritarian-study-1',
            title: '这周每次聊成绩前，先肯定一个做得好的地方。',
            reason: '孩子感受到努力被看见，会更有动力调整方法。',
          ),
        ]);
      },
    );

    test('ChallengeSuggestionSegment falls back to coach adviceId', () {
      const custom = ChallengeSuggestionSegment(
        title: 'Put phones in the basket during dinner.',
      );
      expect(
        custom.effectiveAdviceId,
        ChallengeSuggestionSegment.fallbackAdviceId,
      );
    });

    test('malformed block degrades gracefully to readable text', () {
      const raw = '''
[[SAY_IT_BETTER]]
original: Only the original line was written
[[/SAY_IT_BETTER]]
''';
      expect(parseCoachReply(raw), [
        const CoachProseSegment('original: Only the original line was written'),
      ]);
    });

    test('hides incomplete structured blocks while streaming', () {
      const partial = '''
Let's soften that a bit.
[[SAY_IT_BETTER]]
original: Stop shouting!
warmer: I want to hear you''';
      expect(hasPendingCoachBlock(partial), isTrue);
      expect(parseCoachReply(partial, isStreaming: true), [
        const CoachProseSegment("Let's soften that a bit."),
      ]);

      const partialTag = 'Sure thing.\n[[CHAL';
      expect(hasPendingCoachBlock(partialTag), isTrue);
      expect(parseCoachReply(partialTag, isStreaming: true), [
        const CoachProseSegment('Sure thing.'),
      ]);
    });
  });
}
