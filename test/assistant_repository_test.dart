import 'package:familyflow/data/repositories/assistant_repository.dart';
import 'package:familyflow/data/services/assistant_service.dart';
import 'package:familyflow/domain/assistant/chat_message.dart';
import 'package:familyflow/utils/result.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

ChatMessage m(int i) => ChatMessage(fromUser: i.isEven, text: 'm$i');

void main() {
  late FakeAssistantService service;
  late AssistantRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({'reminder:a:weeklyOn': true});
    service = FakeAssistantService();
    repo = AssistantRepository(service);
  });

  test('history keeps the newest 50 messages', () async {
    await repo.append('a', [for (var i = 0; i < 30; i++) m(i)]);
    await repo.append('a', [for (var i = 30; i < 60; i++) m(i)]);
    final h = await repo.load('a');
    expect(h, hasLength(AssistantRepository.maxMessages));
    expect(h.first, m(10));
    expect(h.last, m(59));
  });

  test('history is per user', () async {
    await repo.append('a', [m(0)]);
    expect(await repo.load('b'), isEmpty);
    await repo.append('b', [m(1)]);
    await repo.clear('a');
    expect(await repo.load('a'), isEmpty);
    expect(await repo.load('b'), [m(1)]);
  });

  test('clearAll removes every conversation and nothing else', () async {
    await repo.append('a', [m(0)]);
    await repo.append('b', [m(1)]);
    await repo.clearAll();
    final p = await SharedPreferences.getInstance();
    expect(p.getKeys(), {'reminder:a:weeklyOn'});
  });

  test('reply relays the service chunks', () async {
    service.chunks = ['Hel', 'lo'];
    final out = await repo
        .reply(systemInstruction: 's', history: [m(0)], message: 'hi')
        .toList();
    expect(out, ['Hel', 'lo']);
    expect(service.calls.single.message, 'hi');
  });

  test('reply errors arrive as AppException', () async {
    service.error = const AppException(AppError.assistantBusy);
    expect(
      repo.reply(systemInstruction: 's', history: const [], message: 'hi'),
      emitsError(
        isA<AppException>().having(
          (e) => e.error,
          'error',
          AppError.assistantBusy,
        ),
      ),
    );
  });

  test('only a normal finish counts as an answer', () {
    expect(isBlockedFinish(null), isFalse);
    expect(isBlockedFinish(FinishReason.stop), isFalse);
    expect(isBlockedFinish(FinishReason.maxTokens), isFalse);
    expect(isBlockedFinish(FinishReason.unknown), isFalse);
    for (final f in [
      FinishReason.safety,
      FinishReason.recitation,
      FinishReason.blocklist,
      FinishReason.prohibitedContent,
      FinishReason.spii,
    ]) {
      expect(isBlockedFinish(f), isTrue, reason: '$f');
    }
  });

  test('Gemini errors map to what the UI can explain', () {
    expect(assistantErrorFor(QuotaExceeded('q')), AppError.assistantBusy);
    expect(assistantErrorFor(ServerException('s')), AppError.unknown);
    expect(assistantErrorFor(Exception('socket')), AppError.network);
  });
}
