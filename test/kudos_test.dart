import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:familyflow/data/repositories/kudos_repository.dart';
import 'package:familyflow/domain/models/kudos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;

  setUp(() => db = FakeFirebaseFirestore());

  test('text length counts like the rules, not like the eye', () {
    expect(Kudos.isValidText('a' * 120), isTrue);
    expect(Kudos.isValidText('a' * 121), isFalse);
    expect(Kudos.isValidText('🎉' * 60), isTrue);
    expect(Kudos.isValidText('🎉' * 61), isFalse);
    expect(Kudos.isValidText('   '), isFalse);
    expect(Kudos.isValidText(' ${'a' * 120} '), isTrue);
  });

  test(
    'KudosRepository sends a trimmed Kudos, lists the newest first, deletes',
    () async {
      final repo = KudosRepository(db);
      await repo.send(
        fid: 'f1',
        fromUid: 'kai',
        toUid: 'mom',
        text: '  Thanks  ',
      );
      await pumpEventQueue();
      final sent = (await repo.watchRecent('f1', limit: 50).first).single;
      expect((sent.fromUid, sent.toUid, sent.text), ('kai', 'mom', 'Thanks'));

      await db.doc('families/f1/kudos/old').set({
        'fromUid': 'mom',
        'toUid': 'kai',
        'text': 'Old',
        'createdAt': Timestamp.fromDate(DateTime(2026)),
      });
      expect(
        [for (final k in await repo.watchRecent('f1', limit: 50).first) k.text],
        ['Thanks', 'Old'],
      );
      expect(await repo.watchRecent('f1', limit: 1).first, hasLength(1));

      await repo.delete('f1', sent.id);
      await pumpEventQueue();
      expect((await repo.watchRecent('f1', limit: 50).first).single.id, 'old');
    },
  );
}
