/// A short thank-you from one Member to another that the whole Family can see
/// (`families/{fid}/kudos/{id}`).
class Kudos {
  const Kudos({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.text,
    required this.createdAt,
  });

  /// In UTF-16 units, as the Firestore rules count: an emoji is 2 or more.
  static const maxTextLength = 120;

  final String id;
  final String fromUid;
  final String toUid;
  final String text;
  final DateTime createdAt;

  /// Whether the rules accept [text] once it is trimmed.
  static bool isValidText(String text) {
    final length = text.trim().length;
    return length > 0 && length <= maxTextLength;
  }
}
