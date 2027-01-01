import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../app/session.dart';
import '../../../../data/repositories/content_repository.dart';
import '../../../../data/repositories/family_repository.dart';
import '../../../../data/repositories/talk_repository.dart';
import '../../../../domain/models/family.dart';
import '../../../../domain/models/talk_deck.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../utils/result.dart';

/// Drives the Mutual-Reveal Talk Deck screen and the Home preview card.
class TalkDeckViewModel extends ChangeNotifier {
  TalkDeckViewModel({
    required Session session,
    required FamilyRepository families,
    required ContentRepository content,
    required TalkRepository talks,
    TalkTheme? initialTheme,
  }) : this._(session, families, content, talks, initialTheme);

  TalkDeckViewModel._(
    this._session,
    this._families,
    this._content,
    this._talks,
    this._filterTheme,
  ) {
    _session.addListener(_sync);
    _sync();
  }

  final Session _session;
  final FamilyRepository _families;
  final ContentRepository _content;
  final TalkRepository _talks;

  String? _fid;
  String? _locale;
  StreamSubscription<List<Member>?>? _membersSub;
  StreamSubscription<TalkRound?>? _roundSub;

  TalkDeck? _deck;
  TalkTheme? _filterTheme;
  String? _previewCardId;
  List<Member> _members = const [];
  TalkRound? _round;
  bool _busy = false;
  AppError? _error;

  UserProfile? get me => _session.profile;
  bool get hasFamily => _fid != null;
  bool get loaded => _deck != null;
  bool get busy => _busy;
  AppError? get error => _error;
  TalkTheme? get filterTheme => _filterTheme;
  TalkRound? get round => _round;
  List<Member> get members => _members;

  List<TalkCard> get filteredCards {
    final deck = _deck;
    if (deck == null) return const [];
    final f = _filterTheme;
    if (f == null) return deck.cards;
    return [
      for (final c in deck.cards)
        if (c.theme == f) c,
    ];
  }

  /// The card currently displayed on screen:
  /// - If the user explicitly browsed/filtered to a card, show that preview.
  /// - Otherwise show the active family round's card (if any).
  /// - Otherwise fall back to the first card in the current filter.
  TalkCard? get activeCard {
    final deck = _deck;
    if (deck == null || deck.cards.isEmpty) return null;
    if (_previewCardId case final pid?) {
      final found = deck.byId(pid);
      if (found != null) return found;
    }
    if (_round case final r?) {
      final found = deck.byId(r.cardId);
      if (found != null) return found;
    }
    final list = filteredCards;
    return list.isEmpty ? deck.cards.first : list.first;
  }

  /// True when the displayed card is the live shared [round].
  bool get showingLiveRound =>
      _round != null && activeCard != null && _round!.cardId == activeCard!.id;

  String? get myAnswer {
    final uid = me?.uid;
    if (uid == null || !showingLiveRound) return null;
    return _round!.answerOf(uid);
  }

  bool get hasAnswered => myAnswer != null;

  bool get isRevealed {
    final uid = me?.uid;
    if (uid == null || !showingLiveRound) return false;
    return _round!.isRevealedFor(uid);
  }

  int get othersCount {
    final uid = me?.uid;
    if (uid == null || !showingLiveRound) return 0;
    return _round!.othersAnsweredCount(uid);
  }

  int get totalAnswered => showingLiveRound ? _round!.responses.length : 0;

  String? nameOf(String uid) {
    for (final m in _members) {
      if (m.uid == uid) return m.displayName;
    }
    return null;
  }

  /// Ordered revealed reflections (family member order, with any departed
  /// responder appended at the end). Empty until [isRevealed] is true.
  List<({String uid, String? name, String answer, bool isMe})>
  get revealedResponses {
    if (!isRevealed) return const [];
    final r = _round!;
    final myUid = me?.uid;
    final seen = <String>{};
    final out = <({String uid, String? name, String answer, bool isMe})>[];
    for (final m in _members) {
      final text = r.responses[m.uid];
      if (text != null) {
        seen.add(m.uid);
        out.add((
          uid: m.uid,
          name: m.displayName,
          answer: text,
          isMe: m.uid == myUid,
        ));
      }
    }
    for (final e in r.responses.entries) {
      if (seen.add(e.key)) {
        out.add((
          uid: e.key,
          name: null,
          answer: e.value,
          isMe: e.key == myUid,
        ));
      }
    }
    return out;
  }

  void setFilter(TalkTheme? theme) {
    if (_filterTheme == theme) return;
    _filterTheme = theme;
    final list = filteredCards;
    if (list.isNotEmpty) {
      // Keep the live round visible if it matches the chosen theme.
      final r = _round;
      if (r != null && list.any((c) => c.id == r.cardId)) {
        _previewCardId = null;
      } else {
        _previewCardId = list.first.id;
      }
    }
    notifyListeners();
  }

  /// Draws the next card in the active theme filter and shares it with the
  /// family when signed into a Family.
  Future<void> drawAnother() async {
    final list = filteredCards;
    if (list.isEmpty) return;
    final current = activeCard;
    final idx = current == null
        ? -1
        : list.indexWhere((c) => c.id == current.id);
    final next = list[(idx + 1) % list.length];
    _previewCardId = next.id;
    _error = null;
    notifyListeners();

    final fid = _fid;
    final uid = me?.uid;
    if (fid == null || uid == null) return;

    _busy = true;
    notifyListeners();
    final res = await _talks.startRound(fid: fid, uid: uid, cardId: next.id);
    _busy = false;
    switch (res) {
      case Ok():
        _previewCardId = null;
      case Err(:final error):
        _error = error;
    }
    notifyListeners();
  }

  /// Seals the current user's reflection on [activeCard]. Creates a new round
  /// first if no round exists for this card yet.
  Future<bool> seal(String text) async {
    final trimmed = text.trim();
    final fid = _fid;
    final uid = me?.uid;
    final card = activeCard;
    if (!TalkRound.isValidAnswer(text) ||
        fid == null ||
        uid == null ||
        card == null) {
      return false;
    }

    _busy = true;
    _error = null;
    notifyListeners();

    String? roundId = showingLiveRound ? _round!.id : null;
    if (roundId == null) {
      final created = await _talks.startRound(
        fid: fid,
        uid: uid,
        cardId: card.id,
      );
      switch (created) {
        case Ok(:final value):
          roundId = value;
          _previewCardId = null;
        case Err(:final error):
          _busy = false;
          _error = error;
          notifyListeners();
          return false;
      }
    }

    final saved = await _talks.sealAnswer(
      fid: fid,
      roundId: roundId,
      uid: uid,
      text: trimmed,
    );
    _busy = false;
    switch (saved) {
      case Ok():
        notifyListeners();
        return true;
      case Err(:final error):
        _error = error;
        notifyListeners();
        return false;
    }
  }

  void _sync() {
    final lang = me?.locale ?? 'en';
    if (lang != _locale) {
      _locale = lang;
      _loadDeck(lang);
    }
    final nextFid = me?.familyId;
    if (nextFid == _fid) return;
    _fid = nextFid;
    _membersSub?.cancel();
    _roundSub?.cancel();
    _members = const [];
    _round = null;
    if (nextFid != null && me != null) {
      _membersSub = _families.watchMembers(nextFid, me!.uid).listen((list) {
        _members = list ?? const [];
        notifyListeners();
      });
      _roundSub = _talks.watchCurrent(nextFid).listen((r) {
        _round = r;
        if (r != null && _previewCardId == r.cardId) {
          _previewCardId = null;
        }
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> _loadDeck(String lang) async {
    final deck = await _content.talkDeck(lang);
    if (_locale != lang) return;
    _deck = deck;
    // If opened with an explicit theme filter from Compare and the current
    // live round is from a different theme, start on a matching card preview.
    if (_filterTheme != null &&
        (_round == null || deck.byId(_round!.cardId)?.theme != _filterTheme)) {
      final matches = filteredCards;
      if (matches.isNotEmpty) _previewCardId = matches.first.id;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeListener(_sync);
    _membersSub?.cancel();
    _roundSub?.cancel();
    super.dispose();
  }
}
