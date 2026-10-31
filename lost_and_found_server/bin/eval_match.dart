// M4 acceptance run against real embeddings: 12 found-item / owner-report
// pairs, one field corrupted at a time across six field types. Every one of
// the 72 corrupted reports must still find its own item (I2).
//
//   GEMINI_API_KEY=... dart run bin/eval_match.dart [pairs.json]
//
// pairs.json defaults to test/fixtures/match_pairs.json; replace it with
// historical pairs from the office when you have them. Also prints the
// weakest relevance any owner had for their own item: the floor must stay
// below it, with a margin.

import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/embedder.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';

Future<void> main(List<String> args) async {
  final key = Platform.environment['GEMINI_API_KEY'];
  if (key == null || key.isEmpty) {
    stderr.writeln(
      'Usage: GEMINI_API_KEY=... dart run bin/eval_match.dart [pairs.json]',
    );
    exit(64);
  }
  final path = args.isEmpty ? 'test/fixtures/match_pairs.json' : args.first;
  final pairs = EvalPair.listFromJson(File(path).readAsStringSync());

  final gemini = GeminiClient(apiKey: key);
  try {
    final embedder = GeminiEmbedder(gemini);
    for (final floor in {relevanceFloor, 0.35, 0.55}) {
      final r = await runCorruptionEval(embedder, pairs, floor: floor);
      stdout.writeln(
        '${floor == relevanceFloor ? 'floor (current)' : 'floor'} $floor: '
        '${r.retained} of ${r.total} kept, '
        '${r.averageResults.toStringAsFixed(1)} of ${pairs.length} items '
        'shown per report on average',
      );
      for (final miss in r.misses) {
        stdout.writeln('    lost: $miss');
      }
      if (floor == relevanceFloor) {
        stdout.writeln(
          '    weakest owner-to-own-item relevance: '
          '${r.lowestTrueRelevance.toStringAsFixed(3)}',
        );
      }
    }
  } finally {
    gemini.close();
  }
}
