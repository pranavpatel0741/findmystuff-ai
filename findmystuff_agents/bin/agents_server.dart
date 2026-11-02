// The assistants over HTTP: MCP for staff at /mcp, A2A for students' campus
// agents at /a2a (agent card at /.well-known/agent-card.json).
//
//   dart run bin/agents_server.dart
//
// FINDMYSTUFF_URL   the FindMyStuff server (default http://localhost:8080/)
// AGENTS_HOST       interface to listen on (default 127.0.0.1, local only)
// AGENTS_PORT       port (default 8095)
// AGENTS_ALLOWED_ORIGINS  comma-separated browser origins allowed to call
// AGENTS_PUBLIC_URL how callers reach this server, for the agent card
//                   (default http://<host>:<port>)
// FINDMYSTUFF_APP_URL the app, for "open in the app" links
//                   (default http://localhost:3000/)
//
// Callers send their own FindMyStuff assistant token as
// `Authorization: Bearer <token>`; this server holds no secrets.

import 'dart:io';

import 'package:findmystuff_agents/findmystuff_agents.dart';

Future<void> main() async {
  final env = Platform.environment;
  final url = env['FINDMYSTUFF_URL'] ?? 'http://localhost:8080/';
  final host = env['AGENTS_HOST'] ?? '127.0.0.1';
  final port = int.tryParse(env['AGENTS_PORT'] ?? '') ?? 8095;
  final server = AgentsHttpServer(
    staffApi: (token) => ServerpodStaffApi(url, token),
    searchApi: (token) => ServerpodSearchApi(url, token),
    a2a: CampusA2a(
      publicUrl: env['AGENTS_PUBLIC_URL'] ?? 'http://$host:$port',
      appUrl: env['FINDMYSTUFF_APP_URL'] ?? 'http://localhost:3000/',
    ),
    allowedOrigins: {
      for (final o in (env['AGENTS_ALLOWED_ORIGINS'] ?? '').split(','))
        if (o.trim().isNotEmpty) o.trim(),
    },
  );
  final http = await server.start(host: host, port: port);
  stdout.writeln(
    'FindMyStuff assistants on http://${http.address.host}:${http.port} '
    '(MCP at /mcp, A2A at /a2a), talking to $url',
  );
}
