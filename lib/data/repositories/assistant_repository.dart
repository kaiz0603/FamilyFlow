import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/assistant/chat_message.dart';
import '../services/assistant_service.dart';

/// Assistant conversations: kept on this device only, per user
/// (docs/PRIVACY.md), and the replies from [AssistantService].
class AssistantRepository {
  AssistantRepository(this._service, [Future<SharedPreferences>? prefs])
    : _prefs = prefs ?? SharedPreferences.getInstance();

  final AssistantService _service;
  final Future<SharedPreferences> _prefs;

  bool get available => _service.available;

  static const maxMessages = 50;
  static const _prefix = 'assistant:';

  Future<List<ChatMessage>> load(String uid) async {
    final raw = (await _prefs).getString('$_prefix$uid');
    if (raw == null) return const [];
    return [
      for (final j in jsonDecode(raw) as List)
        ChatMessage.fromJson((j as Map).cast<String, Object?>()),
    ];
  }

  Future<void> append(String uid, List<ChatMessage> messages) async {
    final all = [...await load(uid), ...messages];
    final kept = all.skip(
      all.length > maxMessages ? all.length - maxMessages : 0,
    );
    await (await _prefs).setString(
      '$_prefix$uid',
      jsonEncode([for (final m in kept) m.toJson()]),
    );
  }

  Future<void> clear(String uid) async => (await _prefs).remove('$_prefix$uid');

  /// Sign-out: no conversation stays on a shared phone.
  Future<void> clearAll() async {
    final p = await _prefs;
    for (final k in p.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await p.remove(k);
    }
  }

  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  }) => _service.reply(
    systemInstruction: systemInstruction,
    history: history,
    message: message,
  );
}
