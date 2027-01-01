import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../app/session.dart';
import '../../../../data/repositories/family_repository.dart';
import '../../../../data/repositories/mood_weather_repository.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/mood_weather.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../utils/result.dart';

/// Daily family Mood Weather state for the Home strip and full check-in screen.
class MoodWeatherViewModel extends ChangeNotifier {
  MoodWeatherViewModel({
    required this._session,
    required this._families,
    required this._moods,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _session.addListener(_follow);
    _follow();
  }

  final Session _session;
  final FamilyRepository _families;
  final MoodWeatherRepository _moods;
  final DateTime Function() _now;
  final List<StreamSubscription<Object?>> _subs = [];
  String? _followedKey;

  List<Member> _members = const [];
  List<Member> get members => _members;

  List<MoodCheckIn> _checkIns = const [];
  List<MoodCheckIn> get checkIns => _checkIns;

  bool _busy = false;
  bool get busy => _busy;

  AppError? _error;
  AppError? get error => _error;

  UserProfile? get me => _session.profile;
  String get today => localDate(_now());

  /// Seven calendar dates ending on [today], oldest first.
  List<String> get last7Days => [
    for (var i = MoodCheckIn.historyDays - 1; i >= 0; i--) addDays(today, -i),
  ];

  String get weekStart => last7Days.first;

  MoodCheckIn? checkInFor(String uid, String date) {
    for (final c in _checkIns) {
      if (c.uid == uid && c.date == date) return c;
    }
    return null;
  }

  MoodCheckIn? get myToday {
    final uid = me?.uid;
    return uid == null ? null : checkInFor(uid, today);
  }

  bool get hasCheckedInToday => myToday != null;

  /// Current family members who checked in today, with the current user first.
  List<({Member member, MoodCheckIn checkIn})> get todayEntries {
    final uid = me?.uid;
    final orderedMembers = [
      ..._members.where((m) => m.uid == uid),
      ..._members.where((m) => m.uid != uid),
    ];
    return [
      for (final m in orderedMembers)
        if (checkInFor(m.uid, today) case final c?) (member: m, checkIn: c),
    ];
  }

  int get checkedInTodayCount => todayEntries.length;
  int get memberCount => _members.length;

  /// Other family members logging a rough weather today, prioritized by urgency
  /// (`stormy` → `rainy` → `tired`) for gentle empathy prompts.
  List<({Member member, MoodCheckIn checkIn})> get roughTodayOthers {
    final uid = me?.uid;
    final list = [
      for (final entry in todayEntries)
        if (entry.member.uid != uid && entry.checkIn.mood.isRough) entry,
    ];
    int priority(MoodWeather m) => switch (m) {
      MoodWeather.stormy => 0,
      MoodWeather.rainy => 1,
      MoodWeather.tired => 2,
      MoodWeather.partlyCloudy => 3,
      MoodWeather.sunny => 4,
    };
    list.sort(
      (a, b) => priority(a.checkIn.mood).compareTo(priority(b.checkIn.mood)),
    );
    return list;
  }

  int daysCheckedInLast7(String uid) {
    final dates = last7Days.toSet();
    return _checkIns
        .where((c) => c.uid == uid && dates.contains(c.date))
        .length;
  }

  void _follow() {
    final me = _session.profile;
    final fid = me?.familyId;
    final key = fid == null ? null : '$fid|$weekStart';
    if (key == _followedKey) return;
    _followedKey = key;
    _cancelSubs();
    _members = const [];
    _checkIns = const [];
    if (me != null && fid != null) {
      _subs
        ..add(
          _families.watchMembers(fid, me.uid).listen((m) {
            _members = m ?? const [];
            notifyListeners();
          }),
        )
        ..add(
          _moods.watchRecent(fid, sinceDate: weekStart).listen((items) {
            _checkIns = items;
            notifyListeners();
          }),
        );
    }
    notifyListeners();
  }

  /// One-tap check-in from Home, preserving any existing need/note for today.
  Future<bool> quickCheckIn(MoodWeather mood) {
    final existing = myToday;
    return saveToday(
      mood: mood,
      need: existing?.need,
      note: existing?.note ?? '',
    );
  }

  Future<bool> saveToday({
    required MoodWeather mood,
    MoodNeed? need,
    String note = '',
  }) async {
    if (!MoodCheckIn.isValidNote(note)) return false;
    return _run(
      () => _moods.saveCheckIn(
        fid: me!.familyId!,
        uid: me!.uid,
        date: today,
        mood: mood,
        need: need,
        note: note,
      ),
    );
  }

  Future<bool> clearToday() => _run(
    () => _moods.deleteCheckIn(fid: me!.familyId!, uid: me!.uid, date: today),
  );

  Future<bool> _run<T>(Future<Result<T>> Function() op) async {
    if (me?.familyId == null) {
      _error = AppError.permissionDenied;
      notifyListeners();
      return false;
    }
    _busy = true;
    _error = null;
    notifyListeners();
    final result = await op();
    _busy = false;
    if (result case Err(:final error)) _error = error;
    notifyListeners();
    return result is Ok;
  }

  void _cancelSubs() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  @override
  void dispose() {
    _session.removeListener(_follow);
    _cancelSubs();
    super.dispose();
  }
}
