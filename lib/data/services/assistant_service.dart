import 'package:firebase_ai/firebase_ai.dart';

import '../../domain/assistant/chat_message.dart';
import '../../utils/result.dart';

/// Gemini model on the free tier of Firebase AI Logic. Non-preview models only:
/// preview ones may need billing (ADR 0008).
const assistantModel = 'gemini-3.5-flash-lite';

/// Streams one Assistant reply. Fails with an [AppException].
abstract interface class AssistantService {
  /// False on the emulators (demo project): AI Logic needs a real project.
  bool get available;

  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  });
}

/// The only file that imports `firebase_ai`.
class GeminiAssistantService implements AssistantService {
  const GeminiAssistantService({required this.available});

  @override
  final bool available;

  @override
  Stream<String> reply({
    required String systemInstruction,
    required List<ChatMessage> history,
    required String message,
  }) async* {
    try {
      final chat = FirebaseAI.googleAI()
          .generativeModel(
            model: assistantModel,
            systemInstruction: Content.system(systemInstruction),
          )
          .startChat(
            history: [
              for (final m in history)
                m.fromUser
                    ? Content.text(m.text)
                    : Content.model([TextPart(m.text)]),
            ],
          );
      await for (final r in chat.sendMessageStream(Content.text(message))) {
        if (r.promptFeedback?.blockReason != null ||
            isBlockedFinish(r.candidates.firstOrNull?.finishReason)) {
          throw const AppException(AppError.assistantBlocked);
        }
        if (r.text case final t? when t.isNotEmpty) yield t;
      }
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(assistantErrorFor(e));
    }
  }
}

/// A reply that stopped for any reason but a normal end or the length limit
/// was blocked (safety, recitation, blocklist, …); its text is not an answer.
bool isBlockedFinish(FinishReason? f) =>
    f != null &&
    f != FinishReason.stop &&
    f != FinishReason.maxTokens &&
    f != FinishReason.unknown;

/// Quota → busy; other Gemini errors are ours (unknown); the rest is the
/// connection (the SDK surfaces it as plain client exceptions).
AppError assistantErrorFor(Object e) => switch (e) {
  QuotaExceeded() => AppError.assistantBusy,
  FirebaseAIException() => AppError.unknown,
  _ => AppError.network,
};
