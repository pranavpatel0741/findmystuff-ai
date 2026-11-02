// Connects to the staff MCP endpoint the way an AI assistant would, lists
// its tools and reads the overview and item list.
//
//   dart run tool/smoke_staff.dart <staff-assistant-token> [mcp-url]
//
// mcp-url defaults to http://127.0.0.1:8095/mcp (bin/agents_server.dart).
// Optional third argument: an item id to set bin "SMOKE-1" on.

import 'dart:io';

import 'package:mcp_dart/mcp_dart.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/smoke_staff.dart <token> [mcp-url]');
    exit(64);
  }
  final url = Uri.parse(
    args.length > 1 ? args[1] : 'http://127.0.0.1:8095/mcp',
  );
  final client = McpClient(
    const Implementation(name: 'findmystuff-smoke', version: '1.0.0'),
  );
  await client.connect(
    StreamableHttpClientTransport(
      url,
      opts: StreamableHttpClientTransportOptions(
        requestInit: {
          'headers': {'Authorization': 'Bearer ${args.first}'},
        },
      ),
    ),
  );
  try {
    final tools = (await client.listTools()).tools;
    stdout.writeln('tools: ${[for (final t in tools) t.name].join(', ')}');
    for (final (name, toolArgs) in [
      ('overview', <String, dynamic>{}),
      ('list_items', <String, dynamic>{'filter': 'all'}),
      if (args.length > 2)
        ('set_bin', {'item_id': int.parse(args[2]), 'bin': 'SMOKE-1'}),
    ]) {
      final result = await client.callTool(
        CallToolRequest(name: name, arguments: toolArgs),
      );
      final text = result.content.whereType<TextContent>().map((c) => c.text);
      stdout.writeln(
        '\n$name${result.isError == true ? ' (error)' : ''}:\n${text.join()}',
      );
    }
  } finally {
    await client.close();
  }
}
