// The staff assistant for a desktop AI app (Claude Desktop and others that
// launch MCP servers over stdio).
//
//   FINDMYSTUFF_TOKEN=... dart run bin/mcp_stdio.dart
//
// FINDMYSTUFF_TOKEN is a staff assistant token from the staff console
// (Assistant access). FINDMYSTUFF_URL is the server, by default
// http://localhost:8080/.

import 'dart:io';

import 'package:findmystuff_agents/findmystuff_agents.dart';
import 'package:mcp_dart/mcp_dart.dart';

Future<void> main() async {
  final token = Platform.environment['FINDMYSTUFF_TOKEN'];
  if (token == null || token.isEmpty) {
    stderr.writeln(
      'Set FINDMYSTUFF_TOKEN to a staff assistant token from the staff '
      'console.',
    );
    exit(64);
  }
  final url =
      Platform.environment['FINDMYSTUFF_URL'] ?? 'http://localhost:8080/';
  await staffMcpServer(
    ServerpodStaffApi(url, token),
  ).connect(StdioServerTransport());
}
