import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/talk_deck.dart';
import '../../utils/result.dart';

/// Shared mutual-reveal Talk Deck rounds under `families/{fid}/talkRounds`.
class TalkRepository {
  TalkRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _rounds(String fid) =>
      _db.collection('families').doc(fid).collection('talkRounds');

  /// Streams the newest active Talk Deck round for the family, or null.
  Stream<TalkRound?> watchCurrent(String fid) =>
      _rounds(fid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .snapshots()
          .map((q) => q.docs.isEmpty ? null : _fromDoc(q.docs.first))
          .handleError((_) {}, test: _isPermissionDenied);

  /// Streams Talk Deck rounds created on or after [since], newest first.
  /// Single-field range query so no composite index is required.
  Stream<List<TalkRound>> watchRecent(String fid, {required DateTime since}) =>
      _rounds(fid)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
          .orderBy('createdAt', descending: true)
          .limit(30)
          .snapshots()
          .map((q) => [for (final d in q.docs) _fromDoc(d)])
          .handleError((_) {}, test: _isPermissionDenied);

  /// Starts a new Talk Deck round with [cardId].
  Future<Result<String>> startRound({
    required String fid,
    required String uid,
    required String cardId,
  }) => guard(() async {
    final ref = _rounds(fid).doc();
    queueWrite(
      ref.set({
        'cardId': cardId,
        'startedBy': uid,
        'responses': <String, Object?>{},
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
    return ref.id;
  });

  /// Seals [uid]'s own reflection on [roundId]. Rules guarantee a member can
  /// only write their own entry under `responses.<uid>`.
  Future<Result<void>> sealAnswer({
    required String fid,
    required String roundId,
    required String uid,
    required String text,
  }) => guard(() async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    queueWrite(_rounds(fid).doc(roundId).update({'responses.$uid': trimmed}));
  });

  static TalkRound _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final j = d.data();
    return TalkRound(
      id: d.id,
      cardId: j['cardId'] as String,
      startedBy: j['startedBy'] as String,
      responses: {
        for (final e in (j['responses'] as Map? ?? {}).entries)
          e.key as String: e.value as String,
      },
      createdAt: (j['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static bool _isPermissionDenied(dynamic e) =>
      e is FirebaseException && e.code == 'permission-denied';
}
