import 'package:flutter/foundation.dart';

import '../../../../app/reminder_sync.dart';
import '../../../../app/session.dart';
import '../../../../data/repositories/assessment_repository.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/family_repository.dart';
import '../../../../data/repositories/profile_repository.dart';
import '../../../../data/repositories/reminder_repository.dart';
import '../../../../domain/models/reminder.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../utils/result.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._session,
    required this._auth,
    required this._profiles,
    required this._families,
    required this._reminders,
    required this._reminderSync,
    required this._assessments,
  }) {
    _loadReminders();
  }

  final Session _session;
  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final FamilyRepository _families;
  final ReminderRepository _reminders;
  final ReminderSync _reminderSync;
  final AssessmentRepository _assessments;

  UserProfile? get profile => _session.profile;
  String? get email => _auth.currentEmail;

  /// False for Google-only accounts: they confirm deletion with Google.
  bool get hasPassword => _auth.hasPassword;

  bool _busy = false;
  bool get busy => _busy;

  AppError? _error;
  AppError? get error => _error;

  ReminderSettings _reminderSettings = const ReminderSettings();
  ReminderSettings get reminders => _reminderSettings;

  /// The OS refused notification permission when a Reminder was turned on.
  bool _notificationsBlocked = false;
  bool get notificationsBlocked => _notificationsBlocked;

  bool _disposed = false;

  Future<void> _loadReminders() async {
    final uid = profile?.uid;
    if (uid == null) return;
    final s = await _reminders.load(uid);
    if (_disposed) return;
    _reminderSettings = s;
    notifyListeners();
  }

  Future<void> setWeekly(bool on) =>
      _changeReminders((s) => s.copyWith(weeklyOn: on), askPermission: on);
  Future<void> setWeekday(int weekday) =>
      _changeReminders((s) => s.copyWith(weekday: weekday));
  Future<void> setWeeklyMinutes(int m) =>
      _changeReminders((s) => s.copyWith(weeklyMinutes: m));
  Future<void> setDaily(bool on) =>
      _changeReminders((s) => s.copyWith(dailyOn: on), askPermission: on);
  Future<void> setDailyMinutes(int m) =>
      _changeReminders((s) => s.copyWith(dailyMinutes: m));
  Future<void> setEvening(bool on) =>
      _changeReminders((s) => s.copyWith(eveningOn: on), askPermission: on);
  Future<void> setEveningMinutes(int m) =>
      _changeReminders((s) => s.copyWith(eveningMinutes: m));

  /// Turning a Reminder on asks for permission first; if refused, it stays off.
  Future<void> _changeReminders(
    ReminderSettings Function(ReminderSettings) change, {
    bool askPermission = false,
  }) async {
    final uid = profile?.uid;
    if (uid == null) return;
    _notificationsBlocked = false;
    if (askPermission && !await _reminders.requestPermission()) {
      _notificationsBlocked = true;
      _notify();
      return;
    }
    _reminderSettings = change(_reminderSettings);
    _notify();
    await _reminders.save(uid, _reminderSettings);
    await _reminderSync.refresh();
  }

  Future<void> setLocale(String locale) async {
    final p = profile;
    if (p == null || p.locale == locale) return;
    await _run(() => _profiles.update(p.uid, locale: locale));
  }

  Future<void> signOut() => _run(_auth.signOut);

  bool get inFamily => profile?.familyId != null;

  Future<bool> leaveFamily() async {
    final p = profile;
    if (p?.familyId == null) return false;
    return _run(() => _families.leaveFamily(p!.familyId!, p));
  }

  /// Re-authenticate first (password, or Google when [password] is null), so a
  /// wrong password or a closed Google picker deletes nothing. Then leave
  /// the Family (or withdraw a request) before the profile goes.
  Future<bool> deleteAccount(String? password) async {
    final p = profile;
    if (p == null) return false;
    var cancelled = false;
    final done = await _run(() async {
      if (password != null) {
        if (await _auth.reauthenticate(password) case final Err<void> e) {
          return e;
        }
      } else {
        switch (await _auth.reauthenticateWithGoogle()) {
          case Err(:final error):
            return Err(error);
          case Ok(value: false):
            cancelled = true;
            return const Ok(null);
          case Ok():
        }
      }
      if (p.pendingFamilyId case final fid?) {
        if (await _families.cancelRequest(fid, p.uid) case final Err<void> e) {
          return e;
        }
      }
      if (p.familyId case final fid?) {
        if (await _families.leaveFamily(fid, p) case final Err<void> e) {
          return e;
        }
      }
      if (await _profiles.delete(p.uid) case final Err<void> e) return e;
      await _reminders.clear(p.uid);
      await _assessments.clearDrafts(p.uid);
      return _auth.deleteCurrentUser();
    });
    return done && !cancelled;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _run(Future<Result<void>> Function() op) async {
    _busy = true;
    _error = null;
    _notify();
    final result = await op();
    _busy = false;
    if (result case Err(:final error)) _error = error;
    _notify();
    return result is Ok;
  }
}
