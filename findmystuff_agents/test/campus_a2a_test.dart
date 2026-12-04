import 'dart:convert';
import 'dart:io';

import 'package:findmystuff_agents/findmystuff_agents.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:test/test.dart';

/// Answers like the server would, and records what it was asked.
class FakeSearchApi implements SearchApi {
  final calls = <String>[];
  Object? failWith;

  LossReportResult _result(int reportId) => LossReportResult(
    reportId: reportId,
    items: [
      ItemSummary(
        id: 7,
        type: ItemType.found,
        category: 'Bag/Backpack',
        status: ItemStatus.active,
        dateLostFound: DateTime.utc(2026, 11, 1),
        imageUrl: 'https://files.example/blurred/7.jpg',
      ),
    ],
  );

  @override
  Future<LossReportResult> findItems(
    String text,
    List<LossField> fields,
    DateTime? lostAt,
  ) async {
    if (failWith != null) throw failWith!;
    calls.add(
      'find "$text" '
      '${[for (final f in fields) '${f.field.name}=${f.value}${f.sure ? '' : '?'}'].join(',')}'
      '${lostAt == null ? '' : ' lost ${lostAt.toIso8601String().substring(0, 10)}'}',
    );
    return _result(41);
  }

  @override
  Future<LossReportResult> searchAgain(int reportId) async {
    calls.add('again $reportId');
    return _result(reportId);
  }

  @override
  Future<List<AgentReportView>> myReports() async => [
    AgentReportView(
      reportId: 41,
      text: 'navy backpack',
      filedAt: DateTime.utc(2026, 11, 1),
      state: LossReportState.open,
      newMatches: true,
      askedInBy: 'Marino Center front desk',
    ),
  ];
}

void main() {
  final a2a = CampusA2a(
    publicUrl: 'https://agents.example.edu/',
    appUrl: 'https://findmystuff.example.edu',
  );
  late FakeSearchApi api;
  setUp(() => api = FakeSearchApi());

  Map<String, dynamic> send(
    List<Map<String, dynamic>> parts, {
    String method = 'SendMessage',
    String role = 'ROLE_USER',
  }) => {
    'jsonrpc': '2.0',
    'id': 'req-1',
    'method': method,
    'params': {
      'message': {
        'messageId': 'm-1',
        'role': role,
        'contextId': 'ctx-9',
        'parts': parts,
      },
    },
  };

  Future<Map<String, dynamic>> v1(Object body) =>
      a2a.handle(body, versionHeader: '1.0', api: api);

  group('the agent card', () {
    final card = a2a.agentCard();

    test('has every field A2A 1.0 requires', () {
      for (final field in [
        'name',
        'description',
        'supportedInterfaces',
        'version',
        'capabilities',
        'defaultInputModes',
        'defaultOutputModes',
        'skills',
      ]) {
        expect(card, contains(field));
      }
      for (final skill in card['skills'] as List) {
        expect(skill, containsPair('id', isA<String>()));
        expect(skill, containsPair('tags', isNotEmpty));
      }
    });

    test('offers JSON-RPC 1.0 and 0.3 at one URL, and bearer sign-in', () {
      expect(card['supportedInterfaces'], [
        {
          'url': 'https://agents.example.edu/a2a',
          'protocolBinding': 'JSONRPC',
          'protocolVersion': '1.0',
        },
        {
          'url': 'https://agents.example.edu/a2a',
          'protocolBinding': 'JSONRPC',
          'protocolVersion': '0.3',
        },
      ]);
      expect(
        card['securitySchemes']['findmystuffToken']['httpAuthSecurityScheme']['scheme'],
        'Bearer',
      );
      expect(card['capabilities']['streaming'], isFalse);
    });
  });

  group('v1.0', () {
    test(
      'a description searches as the student: summary, data, link',
      () async {
        final response = await v1(
          send([
            {'text': 'navy North Face backpack, lost near Snell'},
          ]),
        );
        expect(response['id'], 'req-1');
        final message = response['result']['message'] as Map;
        expect(message['role'], 'ROLE_AGENT');
        expect(message['contextId'], 'ctx-9');
        final parts = message['parts'] as List;
        expect(parts[0]['text'], contains('1 handed-in item could be yours'));
        expect(parts[0], isNot(contains('kind')));
        final data = parts[1]['data'] as Map;
        expect(parts[1]['mediaType'], 'application/json');
        expect(
          data['openInApp'],
          'https://findmystuff.example.edu/#/reports/41',
        );
        expect(data['items'], [
          {
            'id': 7,
            'category': 'Bag/Backpack',
            'handedInOn': '2026-11-01',
            'photo': 'https://files.example/blurred/7.jpg',
          },
        ]);
        // Only public fields, and nothing a ranking could be rebuilt from.
        for (final item in data['items'] as List) {
          expect(
            (item as Map).keys,
            everyElement(isIn(['id', 'category', 'handedInOn', 'photo'])),
          );
        }
        expect(api.calls, [
          'find "navy North Face backpack, lost near Snell" ',
        ]);
      },
    );

    test('structured details are passed on, sure or not', () async {
      await v1(
        send([
          {'text': 'my backpack'},
          {
            'data': {
              'fields': [
                {'field': 'colour', 'value': 'navy', 'sure': true},
                {'field': 'brand', 'value': 'North Face', 'sure': false},
              ],
              'lostAt': '2026-10-30',
            },
          },
        ]),
      );
      expect(api.calls, [
        'find "my backpack" colour=navy,brand=North Face? lost 2026-10-30',
      ]);
    });

    test('a context id that is not text is left out, not a crash', () async {
      final body = send([
        {'text': 'navy North Face backpack, lost near Snell'},
      ]);
      ((body['params'] as Map)['message'] as Map)['contextId'] = 42;
      final message = (await v1(body))['result']['message'] as Map;
      expect(message['role'], 'ROLE_AGENT');
      expect(message['contextId'], isNot(42));
    });

    test('a reportId searches that report again', () async {
      await v1(
        send([
          {
            'data': {'reportId': 41},
          },
        ]),
      );
      expect(api.calls, ['again 41']);
    });

    test('my-reports lists the student\'s reports', () async {
      final response = await v1(
        send([
          {
            'data': {'request': 'my-reports'},
          },
        ]),
      );
      final parts = response['result']['message']['parts'] as List;
      expect(parts[0]['text'], contains('new possible matches'));
      expect(
        parts[0]['text'],
        contains('Marino Center front desk asked you to come in'),
      );
      final report = parts[1]['data']['reports'].single;
      expect(report['reportId'], 41);
      expect(report['askedInBy'], 'Marino Center front desk');
    });

    test('a refusal from the server is an answer, not a crash', () async {
      api.failWith = LossReportRejected(
        reason: 'You’ve filed the most reports allowed for today.',
      );
      final response = await v1(
        send([
          {'text': 'navy bag'},
        ]),
      );
      final parts = response['result']['message']['parts'] as List;
      expect(parts[0]['text'], contains('most reports allowed'));
    });

    test('a refused token becomes HTTP 401', () async {
      api.failWith = ServerpodClientException('Unauthorized', 401);
      await expectLater(
        v1(
          send([
            {'text': 'navy bag'},
          ]),
        ),
        throwsA(isA<A2aUnauthorized>()),
      );
    });
  });

  group('v0.3, for older clients (no A2A-Version header)', () {
    test('the same search, in 0.3 shapes', () async {
      final response = await a2a.handle(
        send(
          [
            {'kind': 'text', 'text': 'navy backpack'},
          ],
          method: 'message/send',
          role: 'user',
        ),
        versionHeader: null,
        api: api,
      );
      final message = response['result'] as Map;
      expect(message['kind'], 'message');
      expect(message['role'], 'agent');
      final parts = message['parts'] as List;
      expect(parts[0]['kind'], 'text');
      expect(parts[1]['kind'], 'data');
      expect(parts[1]['data']['reportId'], 41);
    });
  });

  group('protocol errors', () {
    Future<int?> code(Object body, {String? version = '1.0'}) async =>
        ((await a2a.handle(body, versionHeader: version, api: api))['error']
                as Map?)?['code']
            as int?;

    test('carry the A2A codes', () async {
      expect(await code({'id': 1}), -32600, reason: 'not JSON-RPC');
      expect(
        await code(send([]), version: '2.0'),
        -32009,
        reason: 'unsupported version',
      );
      expect(
        await code({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'GetTask',
          'params': {'id': 'x'},
        }),
        -32001,
        reason: 'no tasks: replies are immediate',
      );
      expect(
        await code({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'SendStreamingMessage',
        }),
        -32004,
      );
      expect(
        await code({'jsonrpc': '2.0', 'id': 1, 'method': 'DeleteEverything'}),
        -32601,
      );
      expect(await code(send([])), -32602, reason: 'no parts');
      expect(
        await code({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'SendMessage',
          'params': ['not', 'an', 'object'],
        }),
        -32602,
        reason: 'params that are not an object',
      );
      expect(
        await code(
          send([
            {'raw': 'aGVsbG8=', 'mediaType': 'image/jpeg'},
          ]),
        ),
        -32005,
        reason: 'files are not read',
      );
      expect(
        await code(
          send([
            {
              'data': {
                'fields': [
                  {'field': 'shoe size', 'value': '9'},
                ],
              },
            },
          ]),
        ),
        -32602,
        reason: 'unknown detail',
      );
      expect(api.calls, isEmpty, reason: 'nothing reached the server');
    });
  });

  group('over HTTP', () {
    late AgentsHttpServer server;
    late int port;
    final tokens = <String>[];

    setUp(() async {
      tokens.clear();
      server = AgentsHttpServer(
        staffApi: (_) => throw StateError('not in these tests'),
        searchApi: (token) {
          tokens.add(token);
          return api;
        },
        a2a: a2a,
      );
      port = (await server.start(port: 0)).port;
    });
    tearDown(() => server.close());

    Future<HttpClientResponse> post(
      Object body, {
      String? token = 'student-token',
      String? origin,
    }) async {
      final request = await HttpClient().postUrl(
        Uri.parse('http://127.0.0.1:$port/a2a'),
      );
      request.headers
        ..contentType = ContentType.json
        ..set('A2A-Version', '1.0');
      if (token != null) request.headers.set('Authorization', 'Bearer $token');
      if (origin != null) request.headers.set('Origin', origin);
      request.write(body is String ? body : jsonEncode(body));
      return request.close();
    }

    test('the card is public', () async {
      final request = await HttpClient().getUrl(
        Uri.parse('http://127.0.0.1:$port/.well-known/agent-card.json'),
      );
      final response = await request.close();
      expect(response.statusCode, HttpStatus.ok);
      final card = jsonDecode(await utf8.decodeStream(response));
      expect(card['name'], 'FindMyStuff AI');
    });

    test('a search goes through with the caller\'s own token', () async {
      final response = await post(
        send([
          {'text': 'navy backpack'},
        ]),
        token: 'tok-of-student-b',
      );
      expect(response.statusCode, HttpStatus.ok);
      final body = jsonDecode(await utf8.decodeStream(response));
      expect(body['result']['message']['role'], 'ROLE_AGENT');
      expect(tokens, ['tok-of-student-b']);
    });

    test('no token is 401; a foreign web page is 403', () async {
      final noToken = await post(send([]), token: null);
      expect(noToken.statusCode, HttpStatus.unauthorized);
      expect(noToken.headers.value('www-authenticate'), startsWith('Bearer'));
      final foreign = await post(send([]), origin: 'https://evil.example');
      expect(foreign.statusCode, HttpStatus.forbidden);
      expect(tokens, isEmpty);
    });

    test('bad JSON is a parse error; huge bodies are refused', () async {
      final bad = await post('{not json');
      expect(jsonDecode(await utf8.decodeStream(bad))['error']['code'], -32700);
      final huge = await post('x' * (AgentsHttpServer.maxA2aBody + 10));
      expect(huge.statusCode, HttpStatus.requestEntityTooLarge);
    });
  });
}
