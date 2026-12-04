import 'dart:math';

import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'search_api.dart';

/// The token was refused by the FindMyStuff server: answered with HTTP 401.
class A2aUnauthorized implements Exception {}

/// A student's campus agent talking to FindMyStuff over A2A (Agent2Agent),
/// JSON-RPC binding. Speaks v1.0 and, for older clients, v0.3: a request
/// without an `A2A-Version` header is v0.3, as the spec requires.
///
/// One thing to do, three ways: search handed-in items as the student, search
/// one of their reports again, or list their reports. Answers are immediate
/// messages (no long-running tasks), carrying a short text and the results
/// as data: public summaries only, newest first, no scores, and a link to
/// claim in the app. Claiming never happens over A2A.
class CampusA2a {
  CampusA2a({required String publicUrl, required String appUrl})
    : publicUrl = _withoutSlash(publicUrl),
      appUrl = _withSlash(appUrl);

  /// Where this adapter is reached, e.g. `https://agents.example.edu`.
  final String publicUrl;

  /// The FindMyStuff app, for links, e.g. `https://findmystuff.example.edu/`.
  final String appUrl;

  static const supportedVersions = {'1.0', '0.3'};

  /// Served at `/.well-known/agent-card.json`.
  Map<String, dynamic> agentCard() => {
    'name': 'FindMyStuff AI',
    'description':
        'Searches every university lost-and-found desk for something a '
        'student lost. Returns blurred photos of handed-in items that could '
        'be theirs, the desk holding each, newest first with no match '
        'scores, and a link to claim in '
        'the FindMyStuff app. Acts only as the student whose token it is '
        'given; each new search counts towards their daily limit.',
    'version': '1.0.0',
    'provider': {'organization': 'FindMyStuff AI', 'url': appUrl},
    'supportedInterfaces': [
      for (final version in ['1.0', '0.3'])
        {
          'url': '$publicUrl/a2a',
          'protocolBinding': 'JSONRPC',
          'protocolVersion': version,
        },
    ],
    'capabilities': {
      'streaming': false,
      'pushNotifications': false,
      'extendedAgentCard': false,
    },
    'defaultInputModes': ['text/plain', 'application/json'],
    'defaultOutputModes': ['text/plain', 'application/json'],
    'skills': [
      {
        'id': 'search-found-items',
        'name': 'Search found items',
        'description':
            'Describe what was lost in words; optionally add a data part '
            '{"fields": [{"field": "colour", "value": "navy", "sure": '
            'true}], "lostAt": "2026-11-01"}. Files a loss report as the '
            'student and returns what could be theirs.',
        'tags': ['lost and found', 'search'],
        'examples': [
          'I lost a navy North Face backpack with a concert sticker near '
              'Snell Library',
        ],
      },
      {
        'id': 'search-again',
        'name': 'Search a report again',
        'description':
            'Send a data part {"reportId": 41} to run one of the student\'s '
            'reports again against what has been handed in since. Does not '
            'count as a new report.',
        'tags': ['lost and found', 'search'],
        'examples': ['{"reportId": 41}'],
      },
      {
        'id': 'my-reports',
        'name': 'List my reports',
        'description':
            'Send a data part {"request": "my-reports"} to list the '
            'student\'s loss reports, and which have new possible matches.',
        'tags': ['lost and found'],
        'examples': ['{"request": "my-reports"}'],
      },
    ],
    'securitySchemes': {
      'findmystuffToken': {
        'httpAuthSecurityScheme': {
          'scheme': 'Bearer',
          'description':
              'A campus assistant token the student creates in the '
              'FindMyStuff app (Profile → Campus assistant).',
        },
      },
    },
    'securityRequirements': [
      {
        'schemes': {
          'findmystuffToken': {'list': <String>[]},
        },
      },
    ],
  };

  /// The protocol version for an `A2A-Version` header value: empty means
  /// 0.3. Null if not supported.
  static String? versionFor(String? header) {
    final v = header?.trim() ?? '';
    if (v.isEmpty) return '0.3';
    final normalised = switch (v) {
      '1' || '1.0' || '1.0.0' => '1.0',
      '0.3' || '0.3.0' => '0.3',
      _ => v,
    };
    return supportedVersions.contains(normalised) ? normalised : null;
  }

  /// Answers one JSON-RPC request with [api] (the caller's own access).
  /// Throws [A2aUnauthorized] if the server refuses the token.
  Future<Map<String, dynamic>> handle(
    Object? body, {
    required String? versionHeader,
    required SearchApi api,
  }) async {
    if (body is! Map<String, dynamic> ||
        body['jsonrpc'] != '2.0' ||
        body['method'] is! String) {
      final id = body is Map ? body['id'] : null;
      return _error(id, -32600, 'Invalid Request');
    }
    final id = body['id'];
    final version = versionFor(versionHeader);
    if (version == null) {
      return _error(
        id,
        -32009,
        'A2A version "$versionHeader" is not supported; use 1.0 or 0.3.',
      );
    }
    final method = body['method'] as String;
    switch (method) {
      case 'SendMessage' || 'message/send':
        break;
      case 'GetTask' || 'tasks/get':
        return _error(
          id,
          -32001,
          'No such task: this agent answers each message straight away.',
        );
      case 'SendStreamingMessage' ||
          'message/stream' ||
          'SubscribeToTask' ||
          'tasks/resubscribe' ||
          'CancelTask' ||
          'tasks/cancel' ||
          'ListTasks' ||
          'GetExtendedAgentCard' ||
          'agent/getAuthenticatedExtendedCard':
        return _error(id, -32004, 'Not supported by this agent: $method.');
      default:
        if (method.contains('PushNotificationConfig') ||
            method.startsWith('tasks/pushNotificationConfig')) {
          return _error(id, -32004, 'Push notifications are not supported.');
        }
        return _error(id, -32601, 'Method not found: $method');
    }

    final params = body['params'];
    final message = params is Map ? params['message'] : null;
    final parts = message is Map ? message['parts'] : null;
    if (parts is! List || parts.isEmpty) {
      return _error(id, -32602, 'Send a message with at least one part.');
    }
    final texts = <String>[];
    Map<String, dynamic>? data;
    var unsupported = false;
    for (final part in parts) {
      if (part is! Map) continue;
      if (part['text'] case final String t when t.trim().isNotEmpty) {
        texts.add(t.trim());
      } else if (part['data'] case final Map<String, dynamic> d) {
        data = {...?data, ...d};
      } else if (part['raw'] != null ||
          part['url'] != null ||
          part['file'] != null) {
        unsupported = true;
      }
    }
    if (texts.isEmpty && data == null) {
      return unsupported
          ? _error(id, -32005, 'Send text or JSON data; files are not read.')
          : _error(id, -32602, 'The message has no text or data.');
    }

    final reply = _Reply(
      version: version,
      contextId: message is Map && message['contextId'] is String
          ? message['contextId'] as String
          : null,
    );
    try {
      final Map<String, dynamic> answer;
      if (data?['reportId'] case final int reportId) {
        answer = _results(await api.searchAgain(reportId), reply);
      } else if (data?['request'] == 'my-reports') {
        answer = _reports(await api.myReports(), reply);
      } else {
        final fields = _fields(data?['fields']);
        if (fields == null) {
          return _error(
            id,
            -32602,
            'fields must be a list of {"field", "value", "sure"}; field is '
            'one of ${LossFieldType.values.map((f) => f.name).join(', ')}.',
          );
        }
        final description = '${data?['description'] ?? texts.join('\n')}';
        final lostAt = DateTime.tryParse('${data?['lostAt'] ?? ''}');
        answer = _results(
          await api.findItems(description, fields, lostAt),
          reply,
        );
      }
      return {'jsonrpc': '2.0', 'id': id, 'result': answer};
    } on LossReportRejected catch (e) {
      return {
        'jsonrpc': '2.0',
        'id': id,
        'result': reply.message(e.reason, {'error': e.reason}),
      };
    } on ServerpodClientException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) throw A2aUnauthorized();
      return _error(id, -32603, 'FindMyStuff could not answer just now.');
    }
  }

  Map<String, dynamic> _results(LossReportResult r, _Reply reply) {
    final link = '$appUrl#/reports/${r.reportId}';
    final n = r.items.length;
    final text = n == 0
        ? 'Nothing handed in matches yet. The report is saved: search it '
              'again later (reportId ${r.reportId}).'
        : '$n handed-in item${n == 1 ? '' : 's'} could be yours. Open $link '
              'to see ${n == 1 ? 'it' : 'them'} and claim; the owner answers '
              'a few questions in the app.';
    return reply.message(text, {
      'reportId': r.reportId,
      'items': [
        for (final i in r.items)
          {
            'id': i.id,
            'category': i.category,
            'handedInOn': i.dateLostFound.toUtc().toIso8601String().substring(
              0,
              10,
            ),
            'photo': ?i.imageUrl,
            // The desk holding it, where an approved owner collects it.
            'heldAt': ?i.heldAt,
          },
      ],
      'openInApp': link,
      'note':
          'Newest first. No match scores are given. Photos are blurred on '
          'purpose; claiming happens only in the app, and an approved owner '
          'collects the item from the desk holding it.',
    });
  }

  Map<String, dynamic> _reports(List<AgentReportView> reports, _Reply reply) {
    // Desks that think they have the item and asked the student in.
    final askedIn = {for (final r in reports) ?r.askedInBy};
    return reply.message(
      reports.isEmpty
          ? 'No loss reports yet.'
          : '${reports.length} loss report${reports.length == 1 ? '' : 's'}'
                '${reports.any((r) => r.newMatches) ? '; some have new '
                          'possible matches: search them again' : ''}'
                '${askedIn.isEmpty ? '' : '; ${askedIn.join(', ')} asked you '
                          'to come in: claim it in the app'}.',
      {
        'reports': [
          for (final r in reports)
            {
              'reportId': r.reportId,
              'text': r.text,
              'filedAt': r.filedAt.toUtc().toIso8601String(),
              'state': r.state.name,
              'newMatches': r.newMatches,
              'askedInBy': r.askedInBy,
              'openInApp': '$appUrl#/reports/${r.reportId}',
            },
        ],
      },
    );
  }

  static List<LossField>? _fields(Object? raw) {
    if (raw == null) return [];
    if (raw is! List) return null;
    final fields = <LossField>[];
    for (final f in raw) {
      if (f is! Map) return null;
      final type = LossFieldType.values
          .where((t) => t.name == f['field'])
          .firstOrNull;
      final value = f['value'];
      if (type == null || value is! String) return null;
      fields.add(
        LossField(field: type, value: value, sure: f['sure'] != false),
      );
    }
    return fields;
  }

  static Map<String, dynamic> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  static String _withSlash(String url) => url.endsWith('/') ? url : '$url/';
  static String _withoutSlash(String url) =>
      url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}

/// An agent reply in the caller's protocol version: v1.0 wraps it as
/// `{"message": ...}` with ROLE_AGENT and plain parts; v0.3 returns the
/// message itself with `kind` fields.
class _Reply {
  _Reply({required this.version, this.contextId});

  final String version;
  final String? contextId;

  static final _random = Random.secure();

  Map<String, dynamic> message(String text, Map<String, dynamic> data) {
    final id = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    if (version == '1.0') {
      return {
        'message': {
          'messageId': id,
          'contextId': ?contextId,
          'role': 'ROLE_AGENT',
          'parts': [
            {'text': text},
            {'data': data, 'mediaType': 'application/json'},
          ],
        },
      };
    }
    return {
      'kind': 'message',
      'messageId': id,
      'contextId': ?contextId,
      'role': 'agent',
      'parts': [
        {'kind': 'text', 'text': text},
        {'kind': 'data', 'data': data},
      ],
    };
  }
}
