// Search against real embeddings: 12 owners file the reports an owner might
// (every detail right, one or two misremembered, a sentence, a short phrase,
// a few words, barely anything) against their 12 items, 17 lookalikes and
// 12 near-identical twins (the same kind, colour, brand and material as an
// owner's item, told apart only by sealed details). Every owner's item must
// be in every one of their results (I2), and the results should be short.
// It also counts where the owner's item ranked (top one, top three), and
// files every report again without the owner's item, as when it was never
// handed in: everything shown then is a lead staff must turn down.
//
//   GEMINI_API_KEY=... dart run bin/eval_match.dart [pairs.json [lookalikes.json [twins.json]]]
//   GEMINI_API_KEY=... dart run bin/eval_match.dart --record <file> [...]
//   dart run bin/eval_match.dart --replay <file> [...]
//
// The files default to test/fixtures/match_pairs.json, match_lookalikes.json
// and match_twins.json; replace them with historical reports from the
// office when you have them. A live run is saved in eval/results/ and
// compared with the last one on the same embedding model; it exits 1 if any
// owner lost their item or any set kept fewer than before.
//
// --record also saves every embedding, keyed by the text and model, so
// --replay can run the same search again with no key and no network. A
// replay saves nothing in eval/results/ and exits 1 if any report comes out
// differently from the live run, or asks for a text that was never
// recorded (a changed fixture, query rule or model).

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/embedder.dart';
import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/replay.dart';
import 'package:lost_and_found_server/src/services/agents/run_log.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';

final _results = Directory('eval/results');

Never _usage([String? problem]) {
  if (problem != null) stderr.writeln(problem);
  stderr.writeln(
    'Usage: GEMINI_API_KEY=... dart run bin/eval_match.dart '
    '[--record <file>] [pairs.json [lookalikes.json [twins.json]]]\n'
    '       dart run bin/eval_match.dart --replay <file> '
    '[pairs.json [lookalikes.json [twins.json]]]',
  );
  exit(64);
}

Future<void> main(List<String> args) async {
  final EvalArgs a;
  try {
    a = EvalArgs.parse(args);
  } on FormatException catch (e) {
    _usage(e.message);
  }
  final replay = a.replay;
  final key = Platform.environment['GEMINI_API_KEY'];
  if (replay == null && (key == null || key.isEmpty)) _usage();
  if (replay != null && !replay.existsSync()) _usage('No ${replay.path}');

  final pairs = EvalPair.listFromJson(
    File(
      a.rest.isNotEmpty ? a.rest[0] : 'test/fixtures/match_pairs.json',
    ).readAsStringSync(),
  );
  final lookalikes = [
    ...Lookalike.listFromJson(
      File(
        a.rest.length > 1 ? a.rest[1] : 'test/fixtures/match_lookalikes.json',
      ).readAsStringSync(),
    ),
    ...Lookalike.listFromJson(
      File(
        a.rest.length > 2 ? a.rest[2] : 'test/fixtures/match_twins.json',
      ).readAsStringSync(),
    ),
  ];

  final recording = replay == null ? Recording() : Recording.load(replay);
  final gemini = replay == null ? GeminiClient(apiKey: key!) : null;
  final model = replay != null
      ? recording.about['model'] as String
      : Platform.environment['GEMINI_EMBEDDING_MODEL'] ??
            GeminiModels.defaultEmbedding;
  final Embedder source = switch ((gemini, a.record)) {
    (null, _) => ReplayEmbedder(
      recording,
      model: model,
      dimensions: GeminiEmbedder.size,
    ),
    (final g?, null) => GeminiEmbedder(g, model: model),
    (final g?, _?) => RecordingEmbedder(
      GeminiEmbedder(g, model: model),
      recording,
    ),
  };
  final embedder = CachingEmbedder(source);

  var failed = false;
  String? summary, savedReport;
  try {
    // The current rule first, then others to compare it with: relative/1,
    // and stricter and looser ones.
    const current = (relativeCutoff, relevanceFloor);
    for (final (relative, floor) in [
      current,
      for (final other in const [(0.5, 0.45), (0.75, 0.35), (1.25, 0.35)])
        if (other != current) other,
    ]) {
      final isCurrent = (relative, floor) == current;
      final r = await runMatchEval(
        embedder,
        pairs,
        lookalikes: lookalikes,
        relative: relative,
        floor: floor,
        withoutOwn: isCurrent,
      );
      stdout.writeln(
        '${isCurrent ? 'Cut-off (current)' : 'Cut-off'}: $relative standard '
        'deviations above the average, floor $floor. '
        '${r.retained} of ${r.total} owners kept their item, '
        '${r.averageResults.toStringAsFixed(1)} of ${r.poolSize} items shown '
        'on average, ${r.droppedByKind} of another kind kept out',
      );
      if (!isCurrent) continue;
      for (final s in r.sets) {
        final rows = [
          for (final row in r.rows)
            if (row.held && row.set == s.name) row,
        ];
        final top3 = rows.where((row) => (row.rank ?? 4) <= 3).length;
        stdout.writeln(
          '  ${s.passed ? 'PASS' : 'FAIL'}  ${s.name}: ${s.retained}/${s.total}'
          ' kept, closest ${s.closest}/${s.total}, top three $top3/${s.total}, '
          '${s.averageShown.toStringAsFixed(1)} shown, '
          '${s.droppedByKind} of another kind kept out, owner\'s item at least '
          '${s.lowestOwnDeviations.toStringAsFixed(2)} deviations above '
          'average (score ${s.lowestOwnRelevance.toStringAsFixed(3)})',
        );
        for (final m in s.misses) {
          stdout.writeln('        lost: $m');
        }
      }
      // The cost of never losing an owner's item: what else they see.
      stdout.writeln(
        '  Other people\'s items shown per report: '
        '${r.averageOthers.toStringAsFixed(1)} on average; '
        '${r.onlyOwn} of ${r.total} reports showed only the owner\'s item; '
        '${r.withLookalike} of ${r.total} showed a lookalike of it.',
      );
      // Retrieval: where the owner's item ranked, kept apart from what a
      // wrong lead could cost (below, and in bin/eval_claims.dart).
      stdout.writeln(
        '  Retrieval: the owner\'s item ranked first in ${r.top(1)} of '
        '${r.total} reports and in the top three in ${r.top(3)} of '
        '${r.total}.',
      );
      final notHeld = r.notHeld;
      final twinsFor = notHeld.where((row) => row.twinShown != null).length;
      stdout.writeln(
        '  Not at the desk (each report again, without the owner\'s item): '
        '${r.notHeldEmpty} of ${notHeld.length} showed nothing; '
        '${r.notHeldAverageShown.toStringAsFixed(1)} other people\'s items '
        'shown on average, each a lead staff must turn down; the '
        'near-identical twin was shown in ${r.notHeldTwinShown} of $twinsFor '
        'and ranked first in ${r.notHeldTwinFirst} of $twinsFor.',
      );
      // relative/3 on the same scores, where every item, of any kind, set
      // the cut-off: what the change to relative/4 did.
      final old = await runMatchEval(
        embedder,
        pairs,
        lookalikes: lookalikes,
        withoutOwn: true,
        everyItemSetsCutoff: true,
      );
      final changed = [
        for (final (i, row) in r.rows.indexed)
          if (jsonEncode(row.toJson()) != jsonEncode(old.rows[i].toJson())) i,
      ].length;
      stdout.writeln(
        '  Under relative/3 (every item sets the cut-off), same scores: '
        '${old.retained} of ${old.total} owners kept their item, '
        '${old.averageResults.toStringAsFixed(1)} of ${old.poolSize} shown on '
        'average; without the owner\'s item, ${old.notHeldEmpty} of '
        '${old.notHeld.length} showed nothing, '
        '${old.notHeldAverageShown.toStringAsFixed(1)} shown on average. '
        '$changed of ${r.rows.length} searches differ from relative/4.',
      );
      failed = !r.passed;
      summary =
          '${r.retained} of ${r.total} owners kept their item; top three '
          '${r.top(3)} of ${r.total}; '
          '${r.averageResults.toStringAsFixed(1)} of ${r.poolSize} shown; '
          'not held: twin shown in ${r.notHeldTwinShown} of $twinsFor';
      final report = EvalReport(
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
        cases: [for (final row in r.rows) row.toJson()],
      );
      if (replay != null) {
        final differs = replayDiffers(report, recording, replay, out: stdout);
        failed |= differs;
        summary =
            '$summary; ${differs ? 'DIFFERENT from' : 'same as'} the live run';
        savedReport = recording.about['liveReport'] as String?;
        continue;
      }
      failed |= report.reportAndCompare(_results, out: stdout);
      savedReport = '${_results.path}/${report.fileName}';
      if (a.record != null) {
        recording.about.addAll({
          'eval': 'match',
          'recordedAt': report.at.toIso8601String(),
          'model': embedder.model,
          'rule': matchRule,
          'liveReport': '${_results.path}/${report.fileName}',
        });
      }
    }
    stdout.writeln('${embedder.calls} embedding calls');
  } on GeminiException catch (e) {
    if (replay == null) rethrow;
    stderr.writeln('REPLAY FAILED: ${e.message}');
    appendRunLog(
      command: _command(args),
      result: 'REPLAY FAILED: not recorded',
    );
    exit(1);
  } finally {
    gemini?.close();
  }
  if (a.record case final file?) {
    recording.save(file);
    stdout.writeln(
      'Recorded ${recording.vectors.length} embeddings in ${file.path}',
    );
  }
  appendRunLog(
    command: _command(args),
    result: '${summary ?? 'no result'}${failed ? '; FAILED' : ''}',
    report: savedReport == null ? null : 'lost_and_found_server/$savedReport',
  );
  if (failed) exit(1);
}

String _command(List<String> args) =>
    ['dart run bin/eval_match.dart', ...args].join(' ');
