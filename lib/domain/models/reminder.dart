import 'challenge.dart';

/// Opt-in device Reminders (PRD F8.3). All off by default.
class ReminderSettings {
  const ReminderSettings({
    this.weeklyOn = false,
    this.weekday = DateTime.sunday,
    this.weeklyMinutes = 19 * 60,
    this.dailyOn = false,
    this.dailyMinutes = 19 * 60,
    this.eveningOn = false,
    this.eveningMinutes = 20 * 60,
  });

  final bool weeklyOn;

  /// `DateTime.monday` (1) … `DateTime.sunday` (7).
  final int weekday;

  /// Minutes after local midnight.
  final int weeklyMinutes;
  final bool dailyOn;
  final int dailyMinutes;

  /// Daily evening nudge for Mood Weather & Tonight's Talk Card.
  final bool eveningOn;
  final int eveningMinutes;

  ReminderSettings copyWith({
    bool? weeklyOn,
    int? weekday,
    int? weeklyMinutes,
    bool? dailyOn,
    int? dailyMinutes,
    bool? eveningOn,
    int? eveningMinutes,
  }) => ReminderSettings(
    weeklyOn: weeklyOn ?? this.weeklyOn,
    weekday: weekday ?? this.weekday,
    weeklyMinutes: weeklyMinutes ?? this.weeklyMinutes,
    dailyOn: dailyOn ?? this.dailyOn,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    eveningOn: eveningOn ?? this.eveningOn,
    eveningMinutes: eveningMinutes ?? this.eveningMinutes,
  );
}

enum ReminderKind { weekly, daily, evening }

/// How the OS repeats a scheduled notification.
enum ReminderRepeat { none, daily, weekly }

/// One notification to schedule. [at] is a local wall-clock time; a weekly
/// Reminder repeats on the same weekday and time, an evening Reminder repeats
/// daily at the same time (or weekly on the other six weekdays when skipping
/// tonight), and a daily Challenge Reminder fires once.
class PlannedReminder {
  const PlannedReminder(this.id, this.kind, this.at, {ReminderRepeat? repeat})
    : repeat =
          repeat ??
          (kind == ReminderKind.weekly
              ? ReminderRepeat.weekly
              : kind == ReminderKind.evening
              ? ReminderRepeat.daily
              : ReminderRepeat.none);

  final int id;
  final ReminderKind kind;
  final DateTime at;
  final ReminderRepeat repeat;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder &&
      other.id == id &&
      other.kind == kind &&
      other.at == at &&
      other.repeat == repeat;

  @override
  int get hashCode => Object.hash(id, kind, at, repeat);

  @override
  String toString() => 'PlannedReminder($id, $kind, $at, repeat: $repeat)';
}

const weeklyReminderId = 1;
const eveningReminderId = 2;
const dailyReminderIdBase = 100;
const eveningSkipReminderIdBase = 200;

/// Which Reminders should exist, given the settings, the Family's newest
/// [challenge], and whether the user already checked in their Mood Weather
/// today ([checkedMoodToday]). Daily Challenge Reminders are one-shots for each
/// remaining day of the week the user has not checked in on, so none outlive
/// the Challenge. Evening Reminders repeat daily and roll to tomorrow if today's
/// time has passed or today's mood is already logged.
List<PlannedReminder> planReminders(
  ReminderSettings s, {
  required String uid,
  required Challenge? challenge,
  required DateTime now,
  bool checkedMoodToday = false,
}) {
  final out = <PlannedReminder>[];
  if (s.weeklyOn) {
    final base = DateTime(
      now.year,
      now.month,
      now.day,
      s.weeklyMinutes ~/ 60,
      s.weeklyMinutes % 60,
    );
    final ahead = (s.weekday - now.weekday) % 7;
    var at = DateTime(
      base.year,
      base.month,
      base.day + ahead,
      base.hour,
      base.minute,
    );
    if (!at.isAfter(now)) {
      at = DateTime(at.year, at.month, at.day + 7, at.hour, at.minute);
    }
    out.add(PlannedReminder(weeklyReminderId, ReminderKind.weekly, at));
  }
  if (s.eveningOn) {
    final todayAt = DateTime(
      now.year,
      now.month,
      now.day,
      s.eveningMinutes ~/ 60,
      s.eveningMinutes % 60,
    );
    if (checkedMoodToday && todayAt.isAfter(now)) {
      // DateTimeComponents.time ignores the calendar date on Android and iOS
      // and would still fire tonight; schedule the other 6 weekdays weekly so
      // tonight stays silent while tomorrow onward keeps repeating.
      for (var d = 1; d <= 6; d++) {
        out.add(
          PlannedReminder(
            eveningSkipReminderIdBase + d,
            ReminderKind.evening,
            DateTime(
              todayAt.year,
              todayAt.month,
              todayAt.day + d,
              todayAt.hour,
              todayAt.minute,
            ),
            repeat: ReminderRepeat.weekly,
          ),
        );
      }
    } else {
      final at = todayAt.isAfter(now)
          ? todayAt
          : DateTime(
              todayAt.year,
              todayAt.month,
              todayAt.day + 1,
              todayAt.hour,
              todayAt.minute,
            );
      out.add(PlannedReminder(eveningReminderId, ReminderKind.evening, at));
    }
  }
  final today = localDate(now);
  if (s.dailyOn &&
      challenge != null &&
      !challenge.isOver(today) &&
      challenge.participants.contains(uid)) {
    final days = challenge.days;
    for (var i = 0; i < days.length; i++) {
      final d = DateTime.parse(days[i]);
      final at = DateTime(
        d.year,
        d.month,
        d.day,
        s.dailyMinutes ~/ 60,
        s.dailyMinutes % 60,
      );
      if (at.isAfter(now) && !challenge.checkedIn(uid, days[i])) {
        out.add(
          PlannedReminder(dailyReminderIdBase + i, ReminderKind.daily, at),
        );
      }
    }
  }
  return out;
}
