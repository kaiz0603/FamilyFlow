import 'package:flutter/foundation.dart';

import '../../../../data/repositories/content_repository.dart';
import '../../../../domain/assessment/compare.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/sample_family.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../domain/models/weekly_wrapped.dart';

enum SandboxTab { home, compare, advice }

/// Pure in-memory state for the interactive Sample Family Sandbox.
/// Performs zero Firestore reads or writes so users can explore Home, Compare,
/// Advice, and Weekly Wrapped safely before creating an account or family.
class SandboxViewModel extends ChangeNotifier {
  SandboxViewModel({
    required this._content,
    String languageCode = 'en',
    SandboxTab initialTab = SandboxTab.home,
    DateTime? now,
  }) : _languageCode = languageCode,
       _tab = initialTab,
       _now = now,
       _data = SampleFamilyData.forLocale(languageCode, now: now) {
    _challenge = _data.challenge;
    _loadAdvice();
  }

  final ContentRepository _content;
  final DateTime? _now;

  String _languageCode;
  SampleFamilyData _data;
  SampleFamilyData get data => _data;

  late Challenge _challenge;
  Challenge get challenge => _challenge;

  Role _activeRole = Role.parent;
  Role get activeRole => _activeRole;
  bool get isParent => _activeRole == Role.parent;

  SandboxTab _tab;
  SandboxTab get tab => _tab;

  List<Advice> _allAdvice = const [];
  bool _adviceLoaded = false;
  bool get adviceLoaded => _adviceLoaded;

  ParentingStyle? _styleFilter;
  ParentingStyle? get styleFilter => _styleFilter;

  String? _tagFilter;
  String? get tagFilter => _tagFilter;

  Member get activePersona =>
      isParent ? _data.parentPersona : _data.childPersona;

  List<Member> get parents => [
    for (final m in _data.members)
      if (m.role == Role.parent) m,
  ];

  List<Member> get children => [
    for (final m in _data.members)
      if (m.role == Role.child) m,
  ];

  String get today => _data.today;

  bool get canCheckInToday => _challenge.canCheckIn(activePersona.uid, today);
  bool get checkedInToday => _challenge.checkedIn(activePersona.uid, today);

  String? nameOf(String uid) =>
      _data.members.where((m) => m.uid == uid).firstOrNull?.displayName;

  Assessment? get latestSelf => _data.assessments
      .where(
        (a) =>
            a.perspective == Perspective.self && a.raterId == activePersona.uid,
      )
      .firstOrNull;

  Assessment? latestByMeFor(String parentUid) => _data.assessments
      .where(
        (a) =>
            a.perspective == Perspective.childView &&
            a.raterId == activePersona.uid &&
            a.subjectParentId == parentUid,
      )
      .firstOrNull;

  List<ParentComparison> get comparisons => _data.comparisonsFor(_activeRole);

  List<Advice> get visibleAdvice => [
    for (final a in _allAdvice)
      if (a.role == _activeRole &&
          (_styleFilter == null || a.style == _styleFilter) &&
          (_tagFilter == null || a.tags.contains(_tagFilter)))
        a,
  ];

  WeeklyWrappedSummary wrappedSummary(String formerMemberLabel) =>
      _data.wrappedFor(
        currentChallenge: _challenge,
        viewerUid: activePersona.uid,
        formerMemberLabel: formerMemberLabel,
      );

  /// Updates demo strings & advice library if the app locale changes.
  void updateLocale(String languageCode) {
    final normalized = languageCode.toLowerCase().startsWith('zh')
        ? 'zh'
        : 'en';
    final currentNormalized = _languageCode.toLowerCase().startsWith('zh')
        ? 'zh'
        : 'en';
    if (normalized == currentNormalized) return;
    _languageCode = normalized;
    final previousCheckIns = _challenge.checkIns;
    _data = SampleFamilyData.forLocale(normalized, now: _now);
    _challenge = Challenge(
      id: _data.challenge.id,
      adviceId: _data.challenge.adviceId,
      title: _data.challenge.title,
      createdBy: _data.challenge.createdBy,
      participants: _data.challenge.participants,
      startDate: _data.challenge.startDate,
      endDate: _data.challenge.endDate,
      finished: _data.challenge.finished,
      checkIns: previousCheckIns,
    );
    _adviceLoaded = false;
    notifyListeners();
    _loadAdvice();
  }

  void setTab(SandboxTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }

  void setRole(Role role) {
    if (_activeRole == role) return;
    _activeRole = role;
    notifyListeners();
  }

  void filterStyle(ParentingStyle? style) {
    _styleFilter = style;
    notifyListeners();
  }

  void filterTag(String? tag) {
    _tagFilter = tag;
    notifyListeners();
  }

  /// Records a local-only demo check-in for the active persona today.
  bool checkInToday() {
    if (!canCheckInToday) return false;
    final uid = activePersona.uid;
    final nextCheckIns = <String, List<String>>{
      for (final e in _challenge.checkIns.entries) e.key: [...e.value],
    };
    final list = nextCheckIns.putIfAbsent(uid, () => []);
    if (!list.contains(today)) {
      list.add(today);
    }
    _challenge = Challenge(
      id: _challenge.id,
      adviceId: _challenge.adviceId,
      title: _challenge.title,
      createdBy: _challenge.createdBy,
      participants: _challenge.participants,
      startDate: _challenge.startDate,
      endDate: _challenge.endDate,
      finished: _challenge.finished,
      checkIns: nextCheckIns,
    );
    notifyListeners();
    return true;
  }

  Future<void> _loadAdvice() async {
    final lang = _languageCode.toLowerCase().startsWith('zh') ? 'zh' : 'en';
    final library = await _content.advice(lang);
    _allAdvice = library.items;
    _adviceLoaded = true;
    notifyListeners();
  }
}
