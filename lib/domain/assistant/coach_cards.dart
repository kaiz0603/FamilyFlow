/// Structured interactive cards embedded inside Assistant replies.
///
/// The Assistant uses lightweight fenced markers (`[[SAY_IT_BETTER]]` and
/// `[[CHALLENGE]]`) so rich cards work with zero extra backend or Worker cost,
/// while plain replies continue to render identically as prose.
sealed class CoachSegment {
  const CoachSegment();
}

/// Plain text paragraph(s) around or between structured cards.
class CoachProseSegment extends CoachSegment {
  const CoachProseSegment(this.text);

  final String text;

  @override
  bool operator ==(Object other) =>
      other is CoachProseSegment && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

/// Before-vs-after phrasing comparison ("Say It Better" / 开口前预演).
class SayItBetterSegment extends CoachSegment {
  const SayItBetterSegment({
    required this.original,
    required this.warmer,
    this.perspective = '',
  });

  final String original;
  final String warmer;
  final String perspective;

  @override
  bool operator ==(Object other) =>
      other is SayItBetterSegment &&
      other.original == original &&
      other.warmer == warmer &&
      other.perspective == perspective;

  @override
  int get hashCode => Object.hash(original, warmer, perspective);
}

/// Actionable 7-day Family Challenge suggestion inside a chat reply.
class ChallengeSuggestionSegment extends CoachSegment {
  const ChallengeSuggestionSegment({
    required this.title,
    this.adviceId,
    this.reason = '',
  });

  /// Optional ID matching an item in `AdviceLibrary`; falls back to a custom
  /// coach ID when starting a Challenge.
  final String? adviceId;
  final String title;
  final String reason;

  static const fallbackAdviceId = 'assistant-coach';

  String get effectiveAdviceId {
    final trimmed = adviceId?.trim();
    if (trimmed == null || trimmed.isEmpty) return fallbackAdviceId;
    return trimmed.length <= 100 ? trimmed : trimmed.substring(0, 100);
  }

  @override
  bool operator ==(Object other) =>
      other is ChallengeSuggestionSegment &&
      other.adviceId == adviceId &&
      other.title == title &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(adviceId, title, reason);
}

final _blockPattern = RegExp(
  r'\[\[\s*(SAY_IT_BETTER|CHALLENGE)\s*\]\]([\s\S]*?)\[\[\s*/\s*\1\s*\]\]',
  caseSensitive: false,
);

/// Matches an opening marker (complete or partially typed at the tail while
/// streaming) so raw markup never flashes during live token streaming.
final _unclosedOpenPattern = RegExp(
  r'\[\[\s*(?:SAY_IT_BETTER|CHALLENGE)\b[\s\S]*$|\[\[\s*(?:S(?:A(?:Y(?:_(?:I(?:T(?:_(?:B(?:E(?:T(?:T(?:E(?:R)?)?)?)?)?)?)?)?)?)?)?)?|C(?:H(?:A(?:L(?:L(?:E(?:N(?:G(?:E)?)?)?)?)?)?)?)?)\s*$',
  caseSensitive: false,
);

/// Parses an Assistant reply into ordered prose and interactive card segments.
///
/// When [isStreaming] is true, any trailing incomplete `[[SAY_IT_BETTER]]` or
/// `[[CHALLENGE]]` block is hidden until its closing marker arrives.
List<CoachSegment> parseCoachReply(String raw, {bool isStreaming = false}) {
  final segments = <CoachSegment>[];
  var cursor = 0;

  void addProse(String slice) {
    final cleaned = slice.trim();
    if (cleaned.isNotEmpty) {
      segments.add(CoachProseSegment(cleaned));
    }
  }

  for (final match in _blockPattern.allMatches(raw)) {
    addProse(raw.substring(cursor, match.start));
    final tag = match.group(1)!.toUpperCase();
    final body = match.group(2) ?? '';
    final parsed = switch (tag) {
      'SAY_IT_BETTER' => _parseSayItBetter(body),
      'CHALLENGE' => _parseChallenge(body),
      _ => null,
    };
    if (parsed != null) {
      segments.add(parsed);
    } else {
      // Malformed block: gracefully fall back to readable text without markers.
      addProse(body);
    }
    cursor = match.end;
  }

  var tail = raw.substring(cursor);
  if (isStreaming) {
    final incomplete = _unclosedOpenPattern.firstMatch(tail);
    if (incomplete != null) {
      tail = tail.substring(0, incomplete.start);
    }
  }
  addProse(tail);
  return segments;
}

/// True when a streaming reply has started emitting a structured card that has
/// not yet closed.
bool hasPendingCoachBlock(String raw) {
  var cursor = 0;
  for (final match in _blockPattern.allMatches(raw)) {
    cursor = match.end;
  }
  return _unclosedOpenPattern.hasMatch(raw.substring(cursor));
}

SayItBetterSegment? _parseSayItBetter(String body) {
  final fields = _parseKeyValues(body, _sayItBetterKeys);
  final original = _stripQuotes(fields['original'] ?? '');
  final warmer = _stripQuotes(fields['warmer'] ?? '');
  final perspective = _stripQuotes(fields['perspective'] ?? '');
  if (original.isEmpty || warmer.isEmpty) return null;
  return SayItBetterSegment(
    original: original,
    warmer: warmer,
    perspective: perspective,
  );
}

ChallengeSuggestionSegment? _parseChallenge(String body) {
  final fields = _parseKeyValues(body, _challengeKeys);
  final title = _stripQuotes(fields['title'] ?? '');
  if (title.isEmpty) return null;
  final rawId = _stripQuotes(fields['id'] ?? '');
  final reason = _stripQuotes(fields['reason'] ?? '');
  return ChallengeSuggestionSegment(
    adviceId: rawId.isEmpty ? null : rawId,
    title: title.length <= 300 ? title : title.substring(0, 300),
    reason: reason,
  );
}

const _sayItBetterKeys = <String, String>{
  'original': 'original',
  'before': 'original',
  'harsh': 'original',
  '原话': 'original',
  '原来想说': 'original',
  '原来的说法': 'original',
  'warmer': 'warmer',
  'after': 'warmer',
  'better': 'warmer',
  'try': 'warmer',
  '更温和': 'warmer',
  '温和说法': 'warmer',
  '换种说法': 'warmer',
  '可以这样说': 'warmer',
  'perspective': 'perspective',
  'impact': 'perspective',
  'feeling': 'perspective',
  '对方感受': 'perspective',
  '对方视角': 'perspective',
  '孩子感受': 'perspective',
  '家长感受': 'perspective',
  '听起来': 'perspective',
};

const _challengeKeys = <String, String>{
  'id': 'id',
  'adviceid': 'id',
  'advice_id': 'id',
  'title': 'title',
  'challenge': 'title',
  'action': 'title',
  '挑战': 'title',
  '本周挑战': 'title',
  '行动': 'title',
  'reason': 'reason',
  'why': 'reason',
  '理由': 'reason',
  '原因': 'reason',
  '帮助': 'reason',
};

Map<String, String> _parseKeyValues(String body, Map<String, String> aliases) {
  final out = <String, String>{};
  String? currentKey;
  final linePattern = RegExp(r'^[-*•\s]*([^:：]{1,24})\s*[:：]\s*(.*)$');

  for (final rawLine in body.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final m = linePattern.firstMatch(line);
    if (m != null) {
      final normalized = m
          .group(1)!
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[\s*_`]'), '');
      final canonical = aliases[normalized];
      if (canonical != null) {
        currentKey = canonical;
        out[canonical] = m.group(2)!.trim();
        continue;
      }
    }
    if (currentKey != null) {
      final prev = out[currentKey]!;
      out[currentKey] = prev.isEmpty ? line : '$prev $line';
    }
  }
  return out;
}

String _stripQuotes(String s) {
  var t = s.trim();
  const pairs = [('"', '"'), ('“', '”'), ('「', '」'), ("'", "'")];
  for (final (open, close) in pairs) {
    if (t.length >= 2 && t.startsWith(open) && t.endsWith(close)) {
      t = t.substring(1, t.length - 1).trim();
    }
  }
  return t;
}
