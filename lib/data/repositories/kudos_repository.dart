import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/kudos.dart';
import '../../utils/result.dart';

/// The Kudos Jar of a Family, `families/{fid}/kudos`.
class KudosRepository {
  KudosRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _kudos(String fid) =>
      _db.collection('families').doc(fid).collection('kudos');

  /// The newest [limit] Kudos, newest first. Errors reach the listener:
  /// swallowing them would leave the screen loading forever.
  Stream<List<Kudos>> watchRecent(String fid, {required int limit}) =>
      _kudos(fid)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((q) => [for (final d in q.docs) _fromDoc(d)]);

  Future<Result<void>> send({
    required String fid,
    required String fromUid,
    required String toUid,
    required String text,
  }) => guard(
    () async => queueWrite(
      _kudos(fid).doc().set({
        'fromUid': fromUid,
        'toUid': toUid,
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    ),
  );

  Future<Result<void>> delete(String fid, String id) =>
      guard(() async => queueWrite(_kudos(fid).doc(id).delete()));

  static Kudos _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) => Kudos(
    id: d.id,
    fromUid: d['fromUid'] as String,
    toUid: d['toUid'] as String,
    text: d['text'] as String,
    // Null until the server has answered.
    createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
