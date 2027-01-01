/// Emotional weather metaphor for a daily family check-in.
/// Stored values are snake_case strings in Firestore (`moodCheckIns`).
enum MoodWeather {
  sunny('sunny'),
  partlyCloudy('partly_cloudy'),
  rainy('rainy'),
  stormy('stormy'),
  tired('tired');

  const MoodWeather(this.stored);
  final String stored;

  /// Rough weather states that trigger a gentle empathy nudge for family members.
  bool get isRough =>
      this == MoodWeather.rainy ||
      this == MoodWeather.stormy ||
      this == MoodWeather.tired;

  static MoodWeather? fromStored(String? value) =>
      values.where((m) => m.stored == value).firstOrNull;
}

/// Optional signal for what would feel most supportive today.
enum MoodNeed {
  space('space'),
  listen('listen'),
  hug('hug'),
  celebrate('celebrate');

  const MoodNeed(this.stored);
  final String stored;

  static MoodNeed? fromStored(String? value) =>
      values.where((n) => n.stored == value).firstOrNull;
}

/// One family member's emotional weather check-in for a single calendar day.
class MoodCheckIn {
  const MoodCheckIn({
    required this.id,
    required this.uid,
    required this.date,
    required this.mood,
    this.need,
    this.note = '',
    required this.updatedAt,
  });

  /// In UTF-16 units, as the Firestore rules count (an emoji is 2 or more).
  static const maxNoteLength = 120;
  static const historyDays = 7;

  static bool isValidNote(String note) => note.trim().length <= maxNoteLength;

  /// Deterministic document ID enforcing one check-in per member per day.
  static String docId(String date, String uid) => '${date}_$uid';

  final String id;
  final String uid;

  /// Local calendar date as `YYYY-MM-DD`.
  final String date;
  final MoodWeather mood;
  final MoodNeed? need;
  final String note;
  final DateTime updatedAt;
}
