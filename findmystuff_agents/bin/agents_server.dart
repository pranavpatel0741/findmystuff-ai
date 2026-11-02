// The assistants over HTTP: MCP for staff at /mcp (and A2A for students in
// a later milestone).
//
//   dart run bin/agents_server.dart
//
// FINDMYSTUFF_URL   the FindMyStuff server (default http://localhost:8080/)
// AGENTS_HOST       interface to listen on (default 127.0.0.1, local only)
// AGENTS_PORT       port (default 8095)
// AGENTS_ALLOWED_ORIGINS  comma-separated browser origins allowed to call
//
// Callers send their own FindMyStuff assistant token as
// `Authorization: Bearer <token>`; this server holds no secrets.

import 'dart:io';

import 'package:findmystuff_agents/findmystuff_agents.dart';

Future<void> main() async {
  final env = Platform.environment;
  final url = env['FINDMYSTUFF_URL'] ?? 'http://localhost:8080/';
  final server = AgentsHttpServer(
    staffApi: (token) => ServerpodStaffApi(url, token),
    allowedOrigins: {
      for (final o in (env['AGENTS_ALLOWED_ORIGINS'] ?? '').split(','))
        if (o.trim().isNotEmpty) o.trim(),
    },
  );
  final http = await server.start(
    host: env['AGENTS_HOST'] ?? '127.0.0.1',
    port: int.tryParse(env['AGENTS_PORT'] ?? '') ?? 8095,
  );
  stdout.writeln(
    'FindMyStuff assistants on http://${http.address.host}:${http.port} '
    '(MCP at /mcp), talking to $url',
  );
}
