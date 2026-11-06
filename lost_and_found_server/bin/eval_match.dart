// Search against real embeddings: 12 owners file the reports an owner might
// (every detail right, one or two misremembered, only their own words,
// barely anything) against their 12 items plus 17 lookalikes. Every owner's
// item must be in every one of their results (I2), and the results should
// be short.
//
//   GEMINI_API_KEY=... dart run bin/eval_match.dart [pairs.json [lookalikes.json]]
//
// The files default to test/fixtures/match_pairs.json and
// match_lookalikes.json; replace them with historical reports from the
// office when you have them. The run is saved in eval/results/ and compared
// with the last one on the same embedding model; it exits 1 if any owner
// lost their item or any set kept fewer than before.

import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/embedder.dart';
import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';

Future<void> main(List<String> args) async {
  final key = Platform.environment['GEMINI_API_KEY'];
  if (key == null || key.isEmpty) {
    stderr.writeln(
      'Usage: GEMINI_API_KEY=... dart run bin/eval_match.dart '
      '[pairs.json [lookalikes.json]]',
    );
    exit(64);
  }
  final pairs = EvalPair.listFromJson(
    File(
      args.isNotEmpty ? args[0] : 'test/fixtures/match_pairs.json',
    ).readAsStringSync(),
  );
  final lookalikes = Lookalike.listFromJson(
    File(
      args.length > 1 ? args[1] : 'test/fixtures/match_lookalikes.json',
    ).readAsStringSync(),
  );

  final gemini = GeminiClient(apiKey: key);
  var failed = false;
  try {
    final model =
        Platform.environment['GEMINI_EMBEDDING_MODEL'] ??
        GeminiModels.defaultEmbedding;
    final embedder = CachingEmbedder(GeminiEmbedder(gemini, model: model));

    for (final relative in {relativeCutoff, 0.25, 1.0, 1.5}) {
      final r = await runMatchEval(
        embedder,
        pairs,
        lookalikes: lookalikes,
        relative: relative,
      );
      final current = relative == relativeCutoff;
      stdout.writeln(
        '${current ? 'Cut-off (current)' : 'Cut-off'}: $relative standard '
        'deviations above the average, floor $relevanceFloor. '
        '${r.retained} of ${r.total} owners kept their item, '
        '${r.averageResults.toStringAsFixed(1)} of ${r.poolSize} items shown '
        'on average',
      );
      if (!current) continue;
      for (final s in r.sets) {
        stdout.writeln(
          '  ${s.passed ? 'PASS' : 'FAIL'}  ${s.name}: ${s.retained}/${s.total}'
          ' kept, closest ${s.closest}/${s.total}, '
          '${s.averageShown.toStringAsFixed(1)} shown, owner\'s item at least '
          '${s.lowestOwnDeviations.toStringAsFixed(2)} deviations above '
          'average (score ${s.lowestOwnRelevance.toStringAsFixed(3)})',
        );
        for (final m in s.misses) {
          stdout.writeln('        lost: $m');
        }
      }
      failed = !r.passed;
      final worse = EvalReport(
        agent: 'match',
        model: embedder.model,
        prompt: matchRule,
        at: DateTime.now().toUtc(),
        skills: {
          for (final s in r.sets)
            s.name: SkillScore(passed: s.retained, total: s.total),
        },
        settings:
            'relative $relativeCutoff, floor $relevanceFloor, '
            'pool ${r.poolSize}',
      ).reportAndCompare(Directory('eval/results'), out: stdout);
      failed |= worse;
    }
    stdout.writeln('${embedder.calls} embedding calls');
  } finally {
    gemini.close();
  }
  if (failed) exit(1);
}
