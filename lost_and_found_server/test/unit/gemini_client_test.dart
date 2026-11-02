import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:test/test.dart';

/// Every way Gemini can fail comes out as a [GeminiException], so callers
/// can turn an outage into a clear message instead of a server error.
void main() {
  GeminiClient client(MockClientHandler handler) => GeminiClient(
    apiKey: 'test',
    httpClient: MockClient(handler),
    retryDelays: const [Duration.zero],
  );

  Future<List<double>> embed(GeminiClient c) =>
      c.embed(model: 'gemini-embedding-2', text: 'text', dimensions: 2);

  test('no answer at all is retried, then reported', () async {
    var calls = 0;
    final c = client((_) async {
      calls++;
      throw http.ClientException('connection refused');
    });
    await expectLater(embed(c), throwsA(isA<GeminiException>()));
    expect(calls, 2, reason: 'one try and one retry');
  });

  test('a billing error is reported at once, not retried', () async {
    var calls = 0;
    final c = client((_) async {
      calls++;
      return http.Response(
        jsonEncode({
          'error': {'message': 'credits depleted'},
        }),
        402,
      );
    });
    await expectLater(
      embed(c),
      throwsA(
        isA<GeminiException>().having((e) => e.statusCode, 'statusCode', 402),
      ),
    );
    expect(calls, 1);
  });

  test('counts the tokens each JSON answer used', () async {
    final c = client(
      (_) async => http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': '{"ok":true}'},
                ],
              },
            },
          ],
          'usageMetadata': {
            'promptTokenCount': 120,
            'candidatesTokenCount': 5,
            'thoughtsTokenCount': 40,
          },
        }),
        200,
      ),
    );
    for (var i = 0; i < 2; i++) {
      await c.generateJson(model: 'm', system: 's', parts: [], schema: {});
    }
    expect(c.usage.calls, 2);
    expect(c.usage.promptTokens, 240);
    expect(c.usage.outputTokens, 10);
    expect(c.usage.thoughtTokens, 80, reason: 'billed as output');
  });

  test('asks for a thinking level only when one is given', () async {
    final configs = <Map<String, dynamic>>[];
    final c = client((request) async {
      configs.add(jsonDecode(request.body)['generationConfig']);
      return http.Response(
        jsonEncode({
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': '{}'},
                ],
              },
            },
          ],
        }),
        200,
      );
    });
    await c.generateJson(model: 'm', system: 's', parts: [], schema: {});
    await c.generateJson(
      model: 'm',
      system: 's',
      parts: [],
      schema: {},
      thinking: ThinkingLevel.low,
    );
    expect(configs[0], isNot(contains('thinkingConfig')));
    expect(configs[1]['thinkingConfig'], {'thinkingLevel': 'low'});
  });

  test('lists models without their prefix, with what each can do', () async {
    final c = client(
      (request) async => request.method == 'GET'
          ? http.Response(
              jsonEncode({
                'models': [
                  {
                    'name': 'models/gemini-3.8-flash',
                    'supportedGenerationMethods': ['generateContent'],
                  },
                ],
              }),
              200,
            )
          : http.Response('', 404),
    );
    final models = await c.listModels();
    expect(models.single.id, 'gemini-3.8-flash');
    expect(models.single.methods, {'generateContent'});
  });

  test('model names come from the passwords, with current defaults', () {
    final defaults = GeminiModels.from({});
    expect(defaults.vision, GeminiModels.defaultVision);
    expect(
      GeminiModels.from({'geminiVisionModel': 'gemini-3.7-flash'}).vision,
      'gemini-3.7-flash',
    );
  });

  test('photo resolution comes from the passwords; a typo keeps the '
      'default', () {
    expect(GeminiModels.from({}).visionResolution, MediaResolution.medium);
    expect(
      GeminiModels.from({'geminiVisionResolution': 'low'}).visionResolution,
      MediaResolution.low,
    );
    expect(
      GeminiModels.from({'geminiVisionResolution': 'hihg'}).visionResolution,
      GeminiModels.defaultVisionResolution,
    );
    expect(
      GeminiModels.from({'geminiVisionThinking': 'medium'}).visionThinking,
      ThinkingLevel.medium,
    );
    expect(GeminiModels.from({}).visionThinking, ThinkingLevel.low);
  });

  test('a server error is retried and can succeed', () async {
    var calls = 0;
    final c = client((_) async {
      calls++;
      return calls == 1
          ? http.Response('busy', 503)
          : http.Response(
              jsonEncode({
                'embedding': {
                  'values': [0.1, 0.2],
                },
              }),
              200,
            );
    });
    expect(await embed(c), [0.1, 0.2]);
    expect(calls, 2);
  });
}
