import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../data/repositories/challenge_repository.dart';
import '../data/repositories/mood_weather_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../domain/models/challenge.dart';
import '../domain/models/mood_weather.dart';
import '../l10n/app_localizations.dart';
import 'session.dart';

/// Keeps the scheduled notifications in step with the signed-in user, their
/// settings, the Family's Challenge, and today's Mood Weather check-in. Lives
/// for the whole app, so Reminders follow changes even while Home is off screen.
class ReminderSync {
  ReminderSync({
    required this._session,
    required this._challenges,
    required this._reminders,
    this._moods,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _session.addListener(_onSession);
    _onSession();
  }

  final Session _session;
  final ChallengeRepository _challenges;
  final MoodWeatherRepository? _moods;
  final ReminderRepository _reminders;
  final DateTime Function() _now;

  StreamSubscription<Challenge?>? _sub;
  StreamSubscription<List<MoodCheckIn>>? _moodSub;
  Challenge? _challenge;
  bool _checkedMoodToday = false;
  String? _key;
  Future<void> _queue = Future.value();

  void _onSession() {
    final p = _session.profile;
    final status = _session.status;
    // Ignore the loading phase: Reminders must survive a cold start.
    if (status == SessionStatus.signedOut) {
      _follow(null, 'out');
    } else if (status == SessionStatus.ready && p != null) {
      _follow(p.familyId, '${p.uid}|${p.familyId}|${p.locale}');
    }
  }

  void _follow(String? fid, String key) {
    if (key == _key) return;
    _key = key;
    _sub?.cancel();
    _sub = null;
    _moodSub?.cancel();
    _moodSub = null;
    _challenge = null;
    _checkedMoodToday = false;
    if (fid == null) {
      refresh();
    } else {
      final uid = _session.profile?.uid;
      // The first event runs refresh(); later ones are Challenge changes.
      _sub = _challenges.watchCurrent(fid).listen((c) {
        _challenge = c;
        refresh();
      });
      if (_moods case final moods? when uid != null) {
        final today = localDate(_now());
        _moodSub = moods.watchRecent(fid, sinceDate: today).listen((items) {
          final currentToday = localDate(_now());
          final checked = items.any(
            (m) => m.uid == uid && m.date == currentToday,
          );
          if (checked != _checkedMoodToday) {
            _checkedMoodToday = checked;
            refresh();
          }
        });
      }
    }
  }

  /// Reschedule now. Call after the settings change.
  Future<void> refresh() =>
      _queue = _queue.then((_) => _run()).catchError((Object e) {
        debugPrint('Reminder sync failed: $e');
      });

  Future<void> _run() async {
    final p = _session.profile;
    if (_session.status == SessionStatus.signedOut) {
      return _reminders.cancelAll();
    }
    if (p == null) return;
    final l = lookupAppLocalizations(Locale(p.locale));
    await _reminders.apply(
      p.uid,
      ReminderTexts(
        title: l.appTitle,
        weeklyBody: l.reminderWeeklyBody,
        dailyBody: l.reminderDailyBody,
        eveningBody: l.reminderEveningBody,
      ),
      challenge: _challenge,
      now: _now(),
      checkedMoodToday: _checkedMoodToday,
    );
  }

  void dispose() {
    _session.removeListener(_onSession);
    _sub?.cancel();
    _moodSub?.cancel();
  }
}
