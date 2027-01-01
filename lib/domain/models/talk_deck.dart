import '../assessment/scoring.dart';

/// Four conversation themes matching FamilyFlow's reflection dimensions.
enum TalkTheme {
  warmth,
  boundaries,
  appreciation,
  dreams;

  static TalkTheme? fromName(String? name) => switch (name) {
    'warmth' => TalkTheme.warmth,
    'boundaries' => TalkTheme.boundaries,
    'appreciation' => TalkTheme.appreciation,
    'dreams' => TalkTheme.dreams,
    _ => null,
  };
}

/// One bilingual NVC conversation prompt card shipped in assets/content/.
class TalkCard {
  const TalkCard({
    required this.id,
    required this.theme,
    required this.prompt,
    required this.parentTip,
    required this.childStarter,
  });

  final String id;
  final TalkTheme theme;
  final String prompt;
  final String parentTip;
  final String childStarter;

  factory TalkCard.fromJson(Map<String, dynamic> j) => TalkCard(
    id: j['id'] as String,
    theme: TalkTheme.values.byName(j['theme'] as String),
    prompt: j['prompt'] as String,
    parentTip: j['parentTip'] as String,
    childStarter: j['childStarter'] as String,
  );
}

class TalkDeck {
  const TalkDeck({required this.version, required this.cards});

  final String version;
  final List<TalkCard> cards;

  TalkCard? byId(String id) {
    for (final c in cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  factory TalkDeck.fromJson(Map<String, dynamic> j) => TalkDeck(
    version: j['contentVersion'] as String,
    cards: [
      for (final c in j['cards'] as List)
        TalkCard.fromJson(c as Map<String, dynamic>),
    ],
  );
}

/// One shared mutual-reveal round stored at `families/{fid}/talkRounds/{id}`.
///
/// Privacy & psychological safety: a member sees their own answer immediately,
/// while other family members' answers stay sealed until at least 2 people
/// (including the viewer) have answered.
class TalkRound {
  const TalkRound({
    required this.id,
    required this.cardId,
    required this.startedBy,
    required this.responses,
    required this.createdAt,
  });

  /// In UTF-16 units, as the Firestore rules count (an emoji is 2 or more).
  static const int maxAnswerLength = 160;

  /// False for an answer the rules would reject.
  static bool isValidAnswer(String text) {
    final length = text.trim().length;
    return length > 0 && length <= maxAnswerLength;
  }

  final String id;
  final String cardId;
  final String startedBy;

  /// `uid -> short reflection` (1..160 chars).
  final Map<String, String> responses;
  final DateTime createdAt;

  bool hasAnswered(String uid) => responses.containsKey(uid);

  String? answerOf(String uid) => responses[uid];

  /// True once [uid] has sealed their reflection AND at least one other family
  /// member has done the same.
  bool isRevealedFor(String uid) => hasAnswered(uid) && responses.length >= 2;

  /// Number of *other* family members who have sealed an answer so far.
  int othersAnsweredCount(String uid) =>
      responses.keys.where((k) => k != uid).length;
}

/// Picks the most helpful conversation theme for a Compare perception gap.
TalkTheme recommendedThemeForGap(({int warmth, int demandingness}) g) {
  final wAbs = g.warmth.abs();
  final dAbs = g.demandingness.abs();
  if (gapBand(g.warmth) == GapBand.same &&
      gapBand(g.demandingness) == GapBand.same) {
    return TalkTheme.appreciation;
  }
  return wAbs >= dAbs ? TalkTheme.warmth : TalkTheme.boundaries;
}
