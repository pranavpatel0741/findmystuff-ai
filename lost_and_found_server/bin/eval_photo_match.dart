// Words, a photo, or both: the three ways a seeker can search, compared on
// photos taken independently (the desk's photo of each item, and the
// owner's own photo of it from another day), with near-identical twins and
// reports for items that were never handed in. Where the owner's item ranks
// (first, top three) is counted apart from the wrong leads shown when it
// isn't at the desk.
//
//   GEMINI_API_KEY=... dart run bin/eval_photo_match.dart [manifest.json]
//   GEMINI_API_KEY=... dart run bin/eval_photo_match.dart --record <file> [manifest.json]
//   dart run bin/eval_photo_match.dart --replay <file> [manifest.json]
//
// The manifest defaults to eval/photos/manifest.json; its shape, and which
// photos to take, are in eval/photos/README.md. Photos are read relative to
// the manifest and stay out of the repository. --record saves every
// embedding and writes each photo's sha256 into the manifest, so --replay
// runs with no key, no network and no photos. A replay saves nothing in
// eval/results/ and exits 1 if any search comes out differently from the
// live run, or a photo or text was never recorded.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:lost_and_found_server/src/services/agents/embedder.dart';
import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/replay.dart';
import 'package:lost_and_found_server/src/services/agents/run_log.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';
import 'package:lost_and_found_server/src/services/photo_match_eval.dart';

final _results = Directory('eval/results');

Never _usage([String? problem]) {
  if (problem != null) stderr.writeln(problem);
  stderr.writeln(
    'Usage: GEMINI_API_KEY=... dart run bin/eval_photo_match.dart '
    '[--record <file>] [manifest.json]\n'
    '       dart run bin/eval_photo_match.dart --replay <file> '
    '[manifest.json]',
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
  if (a.rest.length > 1) _usage('One manifest at most: ${a.rest.join(' ')}');
  final replay = a.replay;
  final key = Platform.environment['GEMINI_API_KEY'];
  if (replay == null && (key == null || key.isEmpty)) _usage();
  if (replay != null && !replay.existsSync()) _usage('No ${replay.path}');

  final manifestFile = File(
    a.rest.isNotEmpty ? a.rest.first : 'eval/photos/manifest.json',
  );
  if (!manifestFile.existsSync()) {
    _usage(
      'No ${manifestFile.path}: copy eval/photos/manifest.example.json and '
      'follow eval/photos/README.md',
    );
  }
  final manifestJson =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
  final PhotoManifest manifest;
  try {
    manifest = PhotoManifest.fromJson(manifestJson);
  } on FormatException catch (e) {
    _usage('${manifestFile.path}: ${e.message}');
  }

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

  // Each photo once, by path. A photo that is here is checked against the
  // sha256 it was recorded with; one that isn't is replayed by its sha256.
  final digests = <String, String>{};
  final vectors = <String, List<double>>{};
  var photoCalls = 0;
  Future<List<double>> photoVector(PhotoRef p) async {
    if (vectors[p.path] case final v?) return v;
    final file = File('${manifestFile.parent.path}/${p.path}');
    final List<double> v;
    if (file.existsSync()) {
      final bytes = file.readAsBytesSync();
      final digest = sha256.convert(bytes).toString();
      if (p.sha256.isNotEmpty && p.sha256 != digest) {
        throw StateError(
          '${file.path} has changed since it was recorded: record again',
        );
      }
      digests[p.path] = digest;
      photoCalls++;
      v = await source.image(bytes);
    } else if (source is ReplayEmbedder && p.sha256.isNotEmpty) {
      v = await source.imageOfDigest(p.sha256);
    } else {
      throw StateError('No photo at ${file.path}');
    }
    return vectors[p.path] = v;
  }

  final PhotoEvalResult r, old;
  try {
    r = await runPhotoMatchEval(embedder, manifest, photoVector);
    // The same scores under relative/3, where every item set the cut-off.
    old = await runPhotoMatchEval(
      embedder,
      manifest,
      photoVector,
      everyItemSetsCutoff: true,
    );
  } on GeminiException catch (e) {
    if (replay == null) rethrow;
    stderr.writeln('REPLAY FAILED: ${e.message}');
    appendRunLog(
      command: _command(args),
      result: 'REPLAY FAILED: not recorded',
    );
    exit(1);
  } on StateError catch (e) {
    stderr.writeln(e.message);
    exit(1);
  } finally {
    gemini?.close();
  }

  for (final row in r.rows) {
    final where = switch (row.pass) {
      PhotoPass.held =>
        '${row.kept! ? 'kept' : 'LOST'}, ranked ${row.rank ?? '-'}',
      PhotoPass.ownRemoved => 'own item removed',
      PhotoPass.neverHandedIn => 'never handed in',
    };
    final twin = row.twinShown == null
        ? ''
        : ', twin ${row.twinShown! ? 'shown' : 'not shown'} '
              '(ranked ${row.twinRank ?? '-'})';
    stdout.writeln(
      '${row.report.padRight(24)} ${row.mode.label.padRight(15)} '
      '$where, ${row.shown} shown$twin',
    );
  }

  String cell(int n, int of) => '$n of $of'.padRight(18);
  String line(String name, String Function(SearchMode m) value) =>
      '  ${name.padRight(44)}'
      '${[for (final m in SearchMode.values) value(m)].join()}';
  final held = r.held(SearchMode.words).length;
  final notHeld = r.notHeld(SearchMode.words).length;
  final twins = r.twinCases(SearchMode.words).length;
  final differ = [
    for (final (i, row) in r.rows.indexed)
      if (jsonEncode(row.toJson()) != jsonEncode(old.rows[i].toJson())) i,
  ].length;
  stdout
    ..writeln(
      '\n${manifest.items.length} items at the desk, '
      '${manifest.reports.length} reports; rule $matchRule.',
    )
    ..writeln(
      line('', (m) => m.label.padRight(18)),
    )
    ..writeln('Retrieval, the owner\'s item at the desk:')
    ..writeln(line('ranked first', (m) => cell(r.top(m, 1), held)))
    ..writeln(line('in the top three', (m) => cell(r.top(m, 3), held)))
    ..writeln(line('shown at all', (m) => cell(r.kept(m), held)))
    ..writeln('Wrong leads, the owner\'s item not at the desk:')
    ..writeln(line('showed nothing', (m) => cell(r.notHeldEmpty(m), notHeld)))
    ..writeln(
      line(
        'items shown on average',
        (m) => r.notHeldAverageShown(m).toStringAsFixed(1).padRight(18),
      ),
    )
    ..writeln(
      line('near-identical twin shown', (m) => cell(r.twinShown(m), twins)),
    )
    ..writeln(
      line(
        'near-identical twin ranked first',
        (m) => cell(r.twinFirst(m), twins),
      ),
    )
    ..writeln('Under relative/3 (every item sets the cut-off), same scores:')
    ..writeln(line('shown at all', (m) => cell(old.kept(m), held)))
    ..writeln(
      line(
        'showed nothing, not at the desk',
        (m) => cell(old.notHeldEmpty(m), notHeld),
      ),
    )
    ..writeln(
      line(
        'items shown on average, not at the desk',
        (m) => old.notHeldAverageShown(m).toStringAsFixed(1).padRight(18),
      ),
    )
    ..writeln(
      '  $differ of ${r.rows.length} searches differ from relative/4.',
    )
    ..writeln(
      '${embedder.calls} text and $photoCalls photo embedding calls, model '
      '${embedder.model}.',
    );

  final report = EvalReport(
    agent: 'photo-match',
    model: embedder.model,
    prompt: matchRule,
    at: DateTime.now().toUtc(),
    skills: {
      for (final m in SearchMode.values) ...{
        'top three, ${m.label}': SkillScore(passed: r.top(m, 3), total: held),
        'nothing shown when not held, ${m.label}': SkillScore(
          passed: r.notHeldEmpty(m),
          total: notHeld,
        ),
      },
    },
    settings:
        'relative $relativeCutoff, floor $relevanceFloor, '
        'pool ${r.poolSize}, text $textWeight, image $imageWeight',
    cases: [for (final row in r.rows) row.toJson()],
  );
  final summary = [
    for (final m in SearchMode.values)
      '${m.label}: top three ${r.top(m, 3)} of $held, twin shown '
          '${r.twinShown(m)} of $twins',
  ].join('; ');

  if (replay != null) {
    final differs = replayDiffers(report, recording, replay, out: stdout);
    if (differs) exitCode = 1;
    appendRunLog(
      command: _command(args),
      result:
          '$summary; ${differs ? 'DIFFERENT from' : 'same as'} the live run',
      report: 'lost_and_found_server/${recording.about['liveReport']}',
    );
    return;
  }
  final worse = report.reportAndCompare(_results, out: stdout);
  if (a.record case final file?) {
    recording.about.addAll({
      'eval': 'photo-match',
      'recordedAt': report.at.toIso8601String(),
      'model': embedder.model,
      'rule': matchRule,
      'liveReport': '${_results.path}/${report.fileName}',
    });
    recording.save(file);
    stdout.writeln(
      'Recorded ${recording.vectors.length} embeddings in ${file.path}',
    );
    // The photos' sha256, so a replay finds their vectors without them.
    for (final list in [manifestJson['items'], manifestJson['reports']]) {
      for (final entry in (list as List).cast<Map<String, dynamic>>()) {
        if (digests[entry['photo']] case final d?) entry['sha256'] = d;
      }
    }
    manifestFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(manifestJson)}\n',
    );
    stdout.writeln('Wrote each photo\'s sha256 into ${manifestFile.path}');
  }
  if (worse) exitCode = 1;
  appendRunLog(
    command: _command(args),
    result: '$summary${worse ? '; WORSE than the last run' : ''}',
    report: 'lost_and_found_server/${_results.path}/${report.fileName}',
  );
}

String _command(List<String> args) =>
    ['dart run bin/eval_photo_match.dart', ...args].join(' ');
