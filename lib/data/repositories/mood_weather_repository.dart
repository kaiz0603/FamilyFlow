import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/mood_weather.dart';
import '../../utils/result.dart';

/// Daily family Mood Weather check-ins (`families/{fid}/moodCheckIns/{date}_{uid}`).
class MoodWeatherRepository {
  MoodWeatherRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _checkIns(String fid) =>
      _db.collection('families').doc(fid).collection('moodCheckIns');

  /// Live stream of check-ins from [sinceDate] (`YYYY-MM-DD`, inclusive) onward,
  /// newest date first. Uses a single-field range query so no composite index is needed.
  Stream<List<MoodCheckIn>> watchRecent(
    String fid, {
    required String sinceDate,
  }) =>
      _checkIns(fid)
          .where('date', isGreaterThanOrEqualTo: sinceDate)
          .orderBy('date', descending: true)
          .snapshots()
          .map((q) {
            final items = <MoodCheckIn>[];
            for (final d in q.docs) {
              final parsed = _parse(d.id, d.data());
              if (parsed != null) items.add(parsed);
            }
            items.sort((a, b) {
              final byDate = b.date.compareTo(a.date);
              return byDate != 0 ? byDate : b.updatedAt.compareTo(a.updatedAt);
            });
            return items;
          })
          .handleError((_) {}, test: _isPermissionDenied);

  /// Creates or updates [uid]'s check-in for [date].
  /// Queues the write offline-first so the local cache reflects it immediately.
  Future<Result<void>> saveCheckIn({
    required String fid,
    required String uid,
    required String date,
    required MoodWeather mood,
    MoodNeed? need,
    String note = '',
  }) => guard(() async {
    final trimmed = note.trim();
    final safeNote = trimmed.length > MoodCheckIn.maxNoteLength
        ? trimmed.substring(0, MoodCheckIn.maxNoteLength)
        : trimmed;
    final ref = _checkIns(fid).doc(MoodCheckIn.docId(date, uid));
    queueWrite(
      ref.set({
        'uid': uid,
        'date': date,
        'mood': mood.stored,
        'need': need?.stored,
        'note': safeNote,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }),
    );
  });

  /// Removes [uid]'s check-in for [date] if they want to clear it.
  Future<Result<void>> deleteCheckIn({
    required String fid,
    required String uid,
    required String date,
  }) => guard(() => _checkIns(fid).doc(MoodCheckIn.docId(date, uid)).delete());

  static MoodCheckIn? _parse(String id, Map<String, dynamic> j) {
    final mood = MoodWeather.fromStored(j['mood'] as String?);
    final uid = j['uid'];
    final date = j['date'];
    if (mood == null || uid is! String || date is! String) return null;
    return MoodCheckIn(
      id: id,
      uid: uid,
      date: date,
      mood: mood,
      need: MoodNeed.fromStored(j['need'] as String?),
      note: (j['note'] as String?) ?? '',
      updatedAt:
          (j['updatedAt'] as Timestamp?)?.toDate() ??
          (j['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  static bool _isPermissionDenied(dynamic e) =>
      e is FirebaseException && e.code == 'permission-denied';
}
