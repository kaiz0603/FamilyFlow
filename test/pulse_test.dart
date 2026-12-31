import 'package:familyflow/domain/assessment/pulse.dart';
import 'package:familyflow/domain/models/assessment.dart';
import 'package:flutter_test/flutter_test.dart';

Assessment a(
  String id, {
  String rater = 'kai',
  String subject = 'mom',
  String version = '1.1',
}) => Assessment(
  id: id,
  raterId: rater,
  subjectParentId: subject,
  perspective: Perspective.childView,
  warmth: 50,
  demandingness: 50,
  style: ParentingStyle.authoritative,
  contentVersion: version,
  createdAt: DateTime(2026),
);

void main() {
  test('day 29 is not due, day 30 is, whatever the time of day', () {
    final last = DateTime(2026, 12, 2, 23, 50);
    expect(isPulseDue(last, DateTime(2026, 12, 31, 23, 59)), isFalse);
    expect(isPulseDue(last, DateTime(2027, 1, 1, 0, 5)), isTrue);
    expect(calendarDaysBetween(last, DateTime(2027, 1, 1, 0, 5)), 30);
  });

  // Only bites where March 8 2026 has a clock change: CI runs this file in
  // New York time.
  test('a clock change does not shift the count', () {
    expect(calendarDaysBetween(DateTime(2026, 3), DateTime(2026, 3, 31)), 30);
  });

  test('a last Assessment in the future is not due', () {
    expect(isPulseDue(DateTime(2027, 3), DateTime(2027)), isFalse);
  });

  test('previous: same Rater, Subject and major version, newest first', () {
    final all = [
      a('other-rater', rater: 'mia'),
      a('other-subject', subject: 'dad'),
      a('other-major', version: '2.0'),
      a('newest', version: '1.0'),
      a('older'),
    ];
    Assessment? find(List<Assessment> list) => previousComparable(
      list,
      raterId: 'kai',
      subjectParentId: 'mom',
      contentVersion: '1.1',
    );
    expect(find(all)!.id, 'newest');
    expect(find(all.take(3).toList()), isNull);
    expect(find(const []), isNull);
  });
}
