import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../app/session.dart';
import '../../../../data/repositories/assistant_repository.dart';
import '../../../../data/repositories/challenge_repository.dart';
import '../../../../data/repositories/content_repository.dart';
import '../../../../data/services/assistant_instruction.dart';
import '../../../../domain/assistant/assistant_context.dart';
import '../../../../domain/assistant/chat_message.dart';
import '../../../../domain/models/assessment.dart';
import '../../../../domain/models/challenge.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../../utils/result.dart';
import '../../compare/view_models/compare_view_model.dart';

enum AssistantAccess { allowed, underAge, emulator }

/// One user's private chat with the Assistant (ADR 0008).
class AssistantViewModel extends ChangeNotifier {
  AssistantViewModel({
    required this._session,
    required this._repo,
    required this._compare,
    required ChallengeRepository challenges,
    ContentRepository? content,
    this.focusIndex,
  }) {
    if (_session.profile?.familyId case final fid?) {
      _challengeSub = challenges.watchCurrent(fid).listen(
        (c) {
          _challenge = c;
          if (!_disposed) notifyListeners();
        },
        onError: (_) {}, // The chat works without it.
      );
    }
    if (_session.uid case final uid?) {
      _repo.load(uid).then((h) {
        if (_disposed || _messages.isNotEmpty) return;
        _messages = h;
        notifyListeners();
      });
    }
    if (content case final repo?) {
      final locale = _session.profile?.locale ?? 'en';
      repo.advice(locale).then((library) {
        if (_disposed) return;
        _adviceById = {for (final a in library.items) a.id: a};
        notifyListeners();
      }, onError: (_) {});
    }
  }

  final Session _session;
  final AssistantRepository _repo;
  final CompareViewModel _compare;
  StreamSubscription<Challenge?>? _challengeSub;
  Challenge? _challenge;
  Map<String, Advice> _adviceById = const {};

  /// 1-based label of the Member opened from Compare.
  final int? focusIndex;
  bool _disposed = false;

  AssistantAccess get access {
    if (!_repo.available) return AssistantAccess.emulator;
    final p = _session.profile;
    return p != null && assistantAllowed(p.birthYear)
        ? AssistantAccess.allowed
        : AssistantAccess.underAge;
  }

  bool get hasFamily => _session.profile?.familyId != null;

  bool get hasActiveChallenge =>
      _challenge != null && !_challenge!.isOver(localDate(DateTime.now()));

  /// Resolves a local [Advice] card when an inline challenge references its ID.
  Advice? adviceById(String? id) {
    if (id == null) return null;
    return _adviceById[id.trim()];
  }

  bool _sayItBetterMode = false;

  /// Whether the next turn asks the Assistant for a "Say It Better" comparison
  /// card before the user speaks to their family member.
  bool get sayItBetterMode => _sayItBetterMode;

  bool _lastTurnSayItBetter = false;

  void setSayItBetterMode(bool value) {
    if (_sayItBetterMode == value) return;
    _sayItBetterMode = value;
    notifyListeners();
  }

  void toggleSayItBetterMode() => setSayItBetterMode(!_sayItBetterMode);

  List<ChatMessage> _messages = const [];
  List<ChatMessage> get messages => _messages;

  String _streaming = '';

  /// The reply so far, while [sending].
  String get streaming => _streaming;

  bool _sending = false;
  bool get sending => _sending;

  AppError? _error;
  AppError? get error => _error;

  Future<void> send(String text, {bool? sayItBetter}) async {
    final t = text.trim();
    if (t.isEmpty || _sending || access != AssistantAccess.allowed) return;
    final useSayItBetter = sayItBetter ?? _sayItBetterMode;
    _lastTurnSayItBetter = useSayItBetter;
    _sayItBetterMode = false;
    // A failed question not retried is replaced, so turns keep alternating.
    final kept = _messages.lastOrNull?.fromUser == true
        ? _messages.sublist(0, _messages.length - 1)
        : _messages;
    _messages = [...kept, ChatMessage(fromUser: true, text: t)];
    await _ask(sayItBetter: useSayItBetter);
  }

  /// Sends the last question again after an error.
  Future<void> retry() async {
    if (_error == null || _sending || _messages.lastOrNull?.fromUser != true) {
      return;
    }
    await _ask(sayItBetter: _lastTurnSayItBetter);
  }

  Future<void> clear() async {
    if (_session.uid case final uid?) await _repo.clear(uid);
    _messages = const [];
    _error = null;
    _sayItBetterMode = false;
    _lastTurnSayItBetter = false;
    notifyListeners();
  }

  /// Answers the last message, which is the user's.
  Future<void> _ask({required bool sayItBetter}) async {
    final uid = _session.uid;
    final me = _session.profile;
    if (uid == null || me == null) return;
    final question = _messages.last;
    final history = _messages.sublist(0, _messages.length - 1);
    _sending = true;
    _error = null;
    _streaming = '';
    notifyListeners();
    try {
      final context = buildAssistantContext(
        role: me.role,
        viewerUid: uid,
        cards: _compare.cards,
        children: _compare.children,
        locale: me.locale,
        focusIndex: focusIndex,
        challenge: _challenge,
      );
      await for (final chunk in _repo.reply(
        systemInstruction: assistantInstruction(
          me.locale,
          context,
          sayItBetter: sayItBetter,
        ),
        history: history,
        message: question.text,
      )) {
        // Leaving the screen stops the reply (and its quota use).
        if (_disposed) return;
        _streaming += chunk;
        notifyListeners();
      }
      // Signed out or closed meanwhile: sign-out already cleared the chat.
      if (_disposed || _session.uid != uid) return;
      if (_streaming.trim().isEmpty) {
        throw const AppException(AppError.unknown, 'assistant/empty-reply');
      }
      final answer = ChatMessage(fromUser: false, text: _streaming);
      _messages = [..._messages, answer];
      await _repo.append(uid, [question, answer]);
    } catch (e, stack) {
      _error = caughtError(e, stack);
    } finally {
      _sending = false;
      _streaming = '';
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _challengeSub?.cancel();
    super.dispose();
  }
}
