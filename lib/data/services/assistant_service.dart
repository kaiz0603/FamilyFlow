import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/assistant/chat_message.dart';
import '../../utils/result.dart';

/// Streams one Assistant reply. Fails with an [AppException].
abstract interface class AssistantService {
  /// False on the emulators (demo project) and when no Worker URL is set.
  bool get available;

  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  });
}

/// Talks to the Assistant Worker (`worker/`, ADR 0009), which holds the Gemini
/// key and relays Gemini's `streamGenerateContent` SSE stream.
class WorkerAssistantService implements AssistantService {
  WorkerAssistantService({
    required this.url,
    required this.idToken,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String url;

  /// The signed-in user's Firebase ID token; the Worker checks it.
  final Future<String?> Function() idToken;
  final http.Client _client;

  @override
  bool get available => url.isNotEmpty;

  @override
  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  }) async* {
    final http.StreamedResponse res;
    try {
      final req = http.Request('POST', Uri.parse(url))
        ..headers['authorization'] = 'Bearer ${await idToken()}'
        ..headers['content-type'] = 'application/json'
        ..body = jsonEncode({
          'systemInstruction': systemInstruction,
          'history': [
            for (final m in history) {'fromUser': m.fromUser, 'text': m.text},
          ],
          'message': message,
        });
      res = await _client.send(req);
    } catch (_) {
      throw const AppException(AppError.network);
    }
    if (res.statusCode != 200) {
      throw AppException(
        assistantErrorFor(res.statusCode),
        'assistant/${res.statusCode}',
      );
    }
    try {
      final lines = res.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final t = chunkText(jsonDecode(line.substring(5)));
        if (t.isNotEmpty) yield t;
      }
    } on AppException {
      rethrow;
    } on FormatException {
      throw const AppException(AppError.unknown, 'assistant/bad-chunk');
    } catch (_) {
      throw const AppException(AppError.network);
    }
  }
}

/// The text of one Gemini stream chunk. A blocked prompt or reply fails with
/// [AppError.assistantBlocked]: its text is not an answer.
String chunkText(Object? chunk) {
  const blocked = AppException(AppError.assistantBlocked);
  if (chunk case {'promptFeedback': {'blockReason': _?}}) throw blocked;
  final candidate = switch (chunk) {
    {'candidates': [final Map<String, Object?> c, ...]} => c,
    _ => const <String, Object?>{},
  };
  if (isBlockedFinish(candidate['finishReason'] as String?)) throw blocked;
  return switch (candidate) {
    {'content': {'parts': final List<Object?> parts}} => [
      for (final p in parts)
        if (p case {'text': final String t}) t,
    ].join(),
    _ => '',
  };
}

/// A reply that stopped for any reason but a normal end or the length limit
/// was blocked (safety, recitation, blocklist, …).
bool isBlockedFinish(String? f) =>
    f != null &&
    !const {'STOP', 'MAX_TOKENS', 'FINISH_REASON_UNSPECIFIED'}.contains(f);

/// Worker status codes (worker/src/index.ts) → what the UI can explain.
AppError assistantErrorFor(int status) => switch (status) {
  429 => AppError.assistantBusy,
  451 => AppError.assistantRegion,
  _ => AppError.unknown,
};
