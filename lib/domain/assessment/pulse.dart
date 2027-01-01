import '../models/assessment.dart';

/// Pulse Check: repeat an Assessment after a while and see what changed
/// (docs/ASSESSMENT.md).
const pulseAfterDays = 30;

/// Counted in UTC: a local day with a clock change has 23 or 25 hours.
int calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

bool isPulseDue(DateTime last, DateTime now) =>
    calendarDaysBetween(last, now) >= pulseAfterDays;

/// The latest Assessment that a new one can be compared with. [all] is newest
/// first (AssessmentRepository.watchFamily). Other majors used other Items.
Assessment? previousComparable(
  List<Assessment> all, {
  required String raterId,
  required String subjectParentId,
  required String contentVersion,
}) => all
    .where(
      (a) =>
          a.raterId == raterId &&
          a.subjectParentId == subjectParentId &&
          a.majorVersion == contentVersion.split('.').first,
    )
    .firstOrNull;
