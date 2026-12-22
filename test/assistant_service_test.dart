import 'dart:convert';

import 'package:familyflow/data/services/assistant_service.dart';
import 'package:familyflow/domain/assistant/chat_message.dart';
import 'package:familyflow/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String sse(List<Object> chunks) =>
    chunks.map((c) => 'data: ${jsonEncode(c)}\r\n\r\n').join();

Map<String, Object> textChunk(String t, [String? finish]) => {
  'candidates': [
    {
      'content': {
        'role': 'model',
        'parts': [
          {'text': t},
        ],
      },
      'finishReason': ?finish,
    },
  ],
};

void main() {
  late http.Request sent;
  late http.Response Function() respond;

  WorkerAssistantService service() => WorkerAssistantService(
    url: 'https://w.example/',
    idToken: () async => 'tok',
    client: MockClient((req) async {
      sent = req;
      return respond();
    }),
  );

  Stream<String> reply() => service().reply(
    systemInstruction: 'sys',
    history: const [ChatMessage(fromUser: true, text: 'a')],
    message: 'b',
  );

  Matcher fails(AppError e) =>
      emitsError(isA<AppException>().having((x) => x.error, 'error', e));

  test('sends the token and chat, yields the streamed text', () async {
    respond = () =>
        http.Response(sse([textChunk('Hel'), textChunk('lo', 'STOP')]), 200);
    expect(await reply().toList(), ['Hel', 'lo']);
    expect(sent.headers['authorization'], 'Bearer tok');
    expect(jsonDecode(sent.body), {
      'systemInstruction': 'sys',
      'history': [
        {'fromUser': true, 'text': 'a'},
      ],
      'message': 'b',
    });
  });

  test('a blocked prompt or reply is assistantBlocked', () async {
    respond = () => http.Response(
      sse([
        {
          'promptFeedback': {'blockReason': 'SAFETY'},
        },
      ]),
      200,
    );
    await expectLater(reply(), fails(AppError.assistantBlocked));
    respond = () => http.Response(sse([textChunk('x', 'SAFETY')]), 200);
    await expectLater(reply(), fails(AppError.assistantBlocked));
  });

  test('Worker statuses map to what the UI can explain', () async {
    respond = () => http.Response('', 429);
    await expectLater(reply(), fails(AppError.assistantBusy));
    respond = () => http.Response('', 451);
    await expectLater(reply(), fails(AppError.assistantRegion));
    respond = () => http.Response('', 401);
    await expectLater(
      reply(),
      emitsError(
        isA<AppException>()
            .having((x) => x.error, 'error', AppError.unknown)
            .having((x) => x.detail, 'detail', 'assistant/401'),
      ),
    );
    respond = () => throw http.ClientException('offline');
    await expectLater(reply(), fails(AppError.network));
  });

  test('only a normal finish counts as an answer', () {
    for (final f in [null, 'STOP', 'MAX_TOKENS', 'FINISH_REASON_UNSPECIFIED']) {
      expect(isBlockedFinish(f), isFalse, reason: '$f');
    }
    for (final f in ['SAFETY', 'RECITATION', 'BLOCKLIST', 'OTHER', 'SPII']) {
      expect(isBlockedFinish(f), isTrue, reason: f);
    }
  });

  test('no URL means not available', () {
    expect(
      WorkerAssistantService(url: '', idToken: () async => null).available,
      isFalse,
    );
  });
}
