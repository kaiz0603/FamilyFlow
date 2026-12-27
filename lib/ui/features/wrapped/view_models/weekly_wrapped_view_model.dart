import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../app/session.dart';
import '../../../../data/repositories/assessment_repository.dart';
import '../../../../data/repositories/challenge_repository.dart';
import '../../../../data/repositories/family_repository.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../domain/models/weekly_wrapped.dart';

/// Aggregates live family streams into a rolling 7-day [WeeklyWrappedSummary].
class WeeklyWrappedViewModel extends ChangeNotifier {
  WeeklyWrappedViewModel({
    required this._session,
    required this._families,
    required this._challenges,
    required this._assessments,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _session.addListener(_follow);
    _follow();
  }

  final Session _session;
  final FamilyRepository _families;
  final ChallengeRepository _challenges;
  final AssessmentRepository _assessments;
  final DateTime Function() _now;
  final List<StreamSubscription<Object?>> _subs = [];
  String? _followedKey;

  bool _loading = true;
  bool get loading => _loading;

  Family? _family;
  Family? get family => _family;

  List<Member> _members = const [];
  Challenge? _challenge;
  List<Assessment> _assessmentList = const [];
  List<ActivityEntry> _activity = const [];

  UserProfile? get me => _session.profile;
  bool get hasFamily => me?.familyId != null;

  /// Builds the current summary, or null while loading / without a family.
  WeeklyWrappedSummary? summaryFor(String formerMemberLabel) {
    final f = _family;
    final me = this.me;
    if (f == null || me == null) return null;
    return buildWeeklyWrapped(
      family: f,
      members: _members,
      challenge: _challenge,
      assessments: _assessmentList,
      activity: _activity,
      viewerUid: me.uid,
      formerMemberLabel: formerMemberLabel,
      now: _now(),
    );
  }

  void _follow() {
    final me = _session.profile;
    final fid = me?.familyId;
    final key = '${me?.uid}|$fid';
    if (key == _followedKey) return;
    _followedKey = key;
    _cancelSubs();
    _family = null;
    _members = const [];
    _challenge = null;
    _assessmentList = const [];
    _activity = const [];
    _loading = me == null || fid != null;

    if (me != null && fid != null) {
      _subs
        ..add(
          _families.watchFamily(fid).listen((f) {
            _family = f;
            _loading = f == null;
            notifyListeners();
          }),
        )
        ..add(
          _families.watchMembers(fid, me.uid).listen((m) {
            _members = m ?? const [];
            notifyListeners();
          }),
        )
        ..add(
          _challenges.watchCurrent(fid).listen((c) {
            _challenge = c;
            notifyListeners();
          }),
        )
        ..add(
          _challenges.watchActivity(fid, limit: 30).listen((a) {
            _activity = a;
            notifyListeners();
          }),
        )
        ..add(
          _assessments.watchFamily(fid).listen((a) {
            _assessmentList = a;
            notifyListeners();
          }),
        );
    }
    notifyListeners();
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
