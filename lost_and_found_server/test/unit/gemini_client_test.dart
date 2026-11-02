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
