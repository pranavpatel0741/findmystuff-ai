import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mcp_dart/mcp_dart.dart';

import 'campus_a2a.dart';
import 'search_api.dart';
import 'staff_api.dart';
import 'staff_mcp.dart';

/// Serves the assistants over HTTP:
/// - `/mcp`: staff assistants (MCP 2026-07-28, stateless; and older
///   clients that open a session with `initialize`);
/// - `/.well-known/agent-card.json` and `/a2a`: students' campus agents
///   (A2A, JSON-RPC);
/// - `/health`.
///
/// Every request is answered with the caller's own FindMyStuff token, passed
/// through to the FindMyStuff server, which checks it on every call: one
/// person's assistant never acts with another person's sign-in.
class AgentsHttpServer {
  AgentsHttpServer({
    required this.staffApi,
    this.searchApi,
    this.a2a,
    this.allowedOrigins = const {},
  });

  /// Builds the staff API for one caller's token.
  final StaffApi Function(String token) staffApi;

  /// Builds the student search API for one caller's token; with [a2a], turns
  /// A2A on.
  final SearchApi Function(String token)? searchApi;
  final CampusA2a? a2a;

  /// Browser origins allowed to call (`Origin` header). Requests without
  /// one, from desktop assistants and other servers, are allowed.
  final Set<String> allowedOrigins;

  /// The largest A2A request body read; anything bigger is refused.
  static const maxA2aBody = 64 * 1024;

  HttpServer? _server;

  /// Sessions of staff assistants on MCP before 2026-07-28, which open with
  /// `initialize` and send its session id on every later request. Each is
  /// tied to the token that opened it.
  final _sessions = <String, _McpSession>{};

  /// A session unused for this long is closed; the assistant opens another.
  static const mcpSessionIdle = Duration(minutes: 30);

  /// Binds to [host]:[port]; localhost only by default.
  Future<HttpServer> start({String host = '127.0.0.1', int port = 8095}) async {
    final server = await HttpServer.bind(host, port);
    server.listen((request) => unawaited(_handle(request)));
    return _server = server;
  }

  Future<void> close() async {
    for (final s in _sessions.values) {
      await s.mcp.close();
    }
    _sessions.clear();
    await _server?.close(force: true);
  }

  Future<void> _handle(HttpRequest request) async {
    try {
      switch (request.uri.path) {
        case '/health':
          request.response.write('ok');
          await request.response.close();
        case '/mcp':
          await _mcp(request);
        case '/.well-known/agent-card.json' when a2a != null:
          await _agentCard(request);
        case '/a2a' when a2a != null && searchApi != null:
          await _a2a(request);
        default:
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
      }
    } catch (e) {
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {
        // The response was already sent.
      }
    }
  }

  /// The caller's token, after the origin check; null once a refusal has
  /// been sent.
  Future<String?> _admit(HttpRequest request, String who) async {
    final origin = request.headers.value('origin');
    if (origin != null && !allowedOrigins.contains(origin)) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return null;
    }
    final token = bearerToken(request.headers.value('authorization'));
    if (token == null) {
      await _unauthorized(request, 'Send a FindMyStuff $who token');
    }
    return token;
  }

  Future<void> _unauthorized(HttpRequest request, String why) async {
    request.response
      ..statusCode = HttpStatus.unauthorized
      ..headers.set(
        'WWW-Authenticate',
        'Bearer realm="findmystuff", error="invalid_token", '
            'error_description="$why"',
      );
    await request.response.close();
  }

  Future<void> _mcp(HttpRequest request) async {
    final token = await _admit(request, 'staff assistant');
    if (token == null) return;
    await _closeIdle();

    // A later request in an older client's session.
    final id = request.headers.value('mcp-session-id');
    if (id != null) {
      final session = _sessions[id];
      if (session == null || session.token != token) {
        // Unknown, closed, or someone else's: the client starts again.
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      session.used = DateTime.now();
      await session.transport.handleRequest(request);
      await request.response.done;
      if (request.method == 'DELETE') {
        _sessions.remove(id);
        await session.mcp.close();
      }
      return;
    }

    // A 2026-07-28 request stands alone and is closed after it. An older
    // client's initialize opens a session, kept for its later requests.
    final mcp = staffMcpServer(staffApi(token));
    late final StreamableHTTPServerTransport transport;
    String? opened;
    transport = StreamableHTTPServerTransport(
      options: StreamableHTTPServerTransportOptions(
        sessionIdGenerator: _newSessionId,
        onsessioninitialized: (sessionId) {
          opened = sessionId;
          _sessions[sessionId] = _McpSession(token, mcp, transport);
        },
        enableJsonResponse: true,
        // Origin is checked above; the Host header varies behind a proxy.
        enableDnsRebindingProtection: false,
      ),
    );
    await mcp.connect(transport);
    try {
      await transport.handleRequest(request);
      await request.response.done;
    } finally {
      if (opened == null) await mcp.close();
    }
  }

  static final _random = Random.secure();

  static String _newSessionId() => [
    for (var i = 0; i < 16; i++)
      _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();

  Future<void> _closeIdle() async {
    final now = DateTime.now();
    final idle = [
      for (final MapEntry(key: id, value: s) in _sessions.entries)
        if (now.difference(s.used) > mcpSessionIdle) id,
    ];
    for (final id in idle) {
      await _sessions.remove(id)?.mcp.close();
    }
  }

  /// Public, so any agent can discover what this one does and how to sign
  /// in.
  Future<void> _agentCard(HttpRequest request) async {
    if (request.method != 'GET') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
      return;
    }
    request.response
      ..headers.contentType = ContentType.json
      ..headers.set('Access-Control-Allow-Origin', '*')
      ..headers.set('Cache-Control', 'public, max-age=300')
      ..write(jsonEncode(a2a!.agentCard()));
    await request.response.close();
  }

  Future<void> _a2a(HttpRequest request) async {
    if (request.method != 'POST') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
      return;
    }
    final token = await _admit(request, 'campus assistant');
    if (token == null) return;

    final bytes = <int>[];
    await for (final chunk in request) {
      bytes.addAll(chunk);
      if (bytes.length > maxA2aBody) {
        request.response.statusCode = HttpStatus.requestEntityTooLarge;
        await request.response.close();
        return;
      }
    }
    Object? body;
    try {
      body = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return _json(request, {
        'jsonrpc': '2.0',
        'id': null,
        'error': {'code': -32700, 'message': 'Parse error'},
      });
    }
    try {
      final answer = await a2a!.handle(
        body,
        versionHeader: request.headers.value('a2a-version'),
        api: searchApi!(token),
      );
      await _json(request, answer);
    } on A2aUnauthorized {
      await _unauthorized(
        request,
        'The campus assistant token was refused: it may have expired or '
        'been revoked',
      );
    }
  }

  Future<void> _json(HttpRequest request, Object? body) async {
    request.response
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await request.response.close();
  }
}

/// The token in an `Authorization: Bearer <token>` header, if any.
String? bearerToken(String? header) {
  if (header == null) return null;
  final match = RegExp(
    r'^Bearer\s+(\S+)$',
    caseSensitive: false,
  ).firstMatch(header.trim());
  return match?.group(1);
}

/// An older MCP client's open session.
class _McpSession {
  _McpSession(this.token, this.mcp, this.transport);

  final String token;
  final McpServer mcp;
  final StreamableHTTPServerTransport transport;
  DateTime used = DateTime.now();
}
