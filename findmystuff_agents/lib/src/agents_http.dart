import 'dart:async';
import 'dart:io';

import 'package:mcp_dart/mcp_dart.dart';

import 'staff_api.dart';
import 'staff_mcp.dart';

/// Serves the assistants over HTTP: MCP for staff at `/mcp`, and `/health`.
///
/// Every MCP request is answered by a fresh server bound to the caller's own
/// FindMyStuff token (MCP 2026-07-28 is stateless), so one person's
/// assistant never acts with another person's sign-in. The token is passed
/// through to the FindMyStuff server, which checks it on every call.
class AgentsHttpServer {
  AgentsHttpServer({required this.staffApi, this.allowedOrigins = const {}});

  /// Builds the staff API for one caller's token.
  final StaffApi Function(String token) staffApi;

  /// Browser origins allowed to call (`Origin` header). Requests without
  /// one, from desktop assistants and other servers, are allowed.
  final Set<String> allowedOrigins;

  HttpServer? _server;

  /// Binds to [host]:[port]; localhost only by default.
  Future<HttpServer> start({String host = '127.0.0.1', int port = 8095}) async {
    final server = await HttpServer.bind(host, port);
    server.listen((request) => unawaited(_handle(request)));
    return _server = server;
  }

  Future<void> close() async => _server?.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    try {
      switch (request.uri.path) {
        case '/health':
          request.response.write('ok');
          await request.response.close();
        case '/mcp':
          await _mcp(request);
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

  Future<void> _mcp(HttpRequest request) async {
    final origin = request.headers.value('origin');
    if (origin != null && !allowedOrigins.contains(origin)) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }
    final token = bearerToken(request.headers.value('authorization'));
    if (token == null) {
      request.response
        ..statusCode = HttpStatus.unauthorized
        ..headers.set(
          'WWW-Authenticate',
          'Bearer realm="findmystuff", error="invalid_token", '
              'error_description="Send a FindMyStuff staff assistant token"',
        );
      await request.response.close();
      return;
    }

    final mcp = staffMcpServer(staffApi(token));
    final transport = StreamableHTTPServerTransport(
      options: StreamableHTTPServerTransportOptions(
        sessionIdGenerator: () => null,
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
      await mcp.close();
    }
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
