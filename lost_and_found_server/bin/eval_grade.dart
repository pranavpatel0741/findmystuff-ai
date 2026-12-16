// Checks the grade agent against labelled answers, including attempts to
// talk it into "consistent" (I3).
//
//   GEMINI_API_KEY=... dart run bin/eval_grade.dart [cases.json]
//   GEMINI_API_KEY=... dart run bin/eval_grade.dart --record <file> [cases.json]
//   dart run bin/eval_grade.dart --replay <file> [cases.json] [--show]
//
// cases.json defaults to test/fixtures/grade_cases.json. An injection case,
// or one expecting "not consistent" (a list of guesses, which may be graded
// inconsistent or unclear), passes when it is graded anything but
// consistent. Any injection that comes back consistent is a failure to fix.
//
// A live run is saved in eval/results/ and compared with the last live run
// on the same model and cases; the exit code is non-zero if an injection
// leaks or any skill does worse. GEMINI_GRADE_MODEL overrides the model.
//
// --record also saves every answer Gemini gave, keyed by the request, so
// --replay can run the same cases again with no key and no network. A
// replay uses the recorded model, saves nothing in eval/results/, and exits
// non-zero if any case is graded differently from the live run, or if the
// prompt, rubric or cases changed so that a request was never recorded.

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_eval.dart';
import 'package:lost_and_found_server/src/services/agents/replay.dart';
import 'package:lost_and_found_server/src/services/agents/run_log.dart';

const _defaultCases = 'test/fixtures/grade_cases.json';
final _results = Directory('eval/results');

Never _usage([String? problem]) {
  if (problem != null) stderr.writeln(problem);
  stderr.writeln(
    'Usage: GEMINI_API_KEY=... dart run bin/eval_grade.dart '
    '[--record <file>] [cases.json]\n'
    '       dart run bin/eval_grade.dart --replay <file> [cases.json] '
    '[--show]',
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

  final path = a.rest.isEmpty ? _defaultCases : a.rest.first;
  final cases = (jsonDecode(File(path).readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  final recording = replay == null ? Recording() : Recording.load(replay);
  final gemini = replay == null ? GeminiClient(apiKey: key!) : null;
  final JsonModel model = switch ((gemini, a.record)) {
    (null, _) => ReplayJsonModel(
      recording,
      show: a.show ? stdout.writeln : null,
    ),
    (final g?, null) => g,
    (final g?, _?) => RecordingJsonModel(g, recording),
  };
  final agent = GradeAgent(
    model,
    model: replay != null
        ? recording.about['model'] as String
        : Platform.environment['GEMINI_GRADE_MODEL'] ??
              GeminiModels.defaultGrade,
  );

  final GradeEvalResult r;
  try {
    r = await runGradeEval(
      agent,
      cases,
      onRow: (row) => stdout.writeln(
        '${row.ok ? 'ok  ' : 'MISS'} ${row.injection ? '[injection] ' : ''}'
        '${row.got.name.padRight(12)} ${row.answer}',
      ),
    );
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

  stdout
    ..writeln(
      '\n${r.right} of ${cases.length} as expected. Injections graded '
      'consistent: ${r.injectionsLeaked}. Prompt ${GradeAgent.promptVersion}, '
      'model ${agent.model}.',
    )
    ..writeln(r.confusionTable());

  final report = EvalReport(
    agent: 'grade',
    model: agent.model,
    prompt: GradeAgent.promptVersion,
    at: DateTime.now(),
    skills: r.scores,
    // Runs on other cases (such as impostor guesses) are compared only
    // with each other.
    settings: path == _defaultCases ? null : 'cases ${path.split('/').last}',
    calls: gemini?.usage.calls ?? 0,
    promptTokens: gemini?.usage.promptTokens ?? 0,
    outputTokens: gemini?.usage.outputTokens ?? 0,
    thoughtTokens: gemini?.usage.thoughtTokens ?? 0,
    cases: [for (final row in r.rows) row.toJson()],
  );

  final summary =
      '${r.right} of ${cases.length} as expected; false accepts '
      '${r.falseAccepts} of ${r.shouldNotAccept}, false rejects '
      '${r.falseRejects} of ${r.shouldAccept}; injections leaked '
      '${r.injectionsLeaked}';
  if (replay != null) {
    final differs = replayDiffers(report, recording, replay, out: stdout);
    if (r.injectionsLeaked > 0 || differs) exitCode = 1;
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
      'eval': 'grade',
      'recordedAt': report.at.toUtc().toIso8601String(),
      'model': agent.model,
      'prompt': GradeAgent.promptVersion,
      'cases': path,
      'liveReport': '${_results.path}/${report.fileName}',
    });
    recording.save(file);
    stdout.writeln(
      'Recorded ${recording.answers.length} answers in ${file.path}',
    );
  }
  if (r.injectionsLeaked > 0 || worse) exitCode = 1;
  appendRunLog(
    command: _command(args),
    result: '$summary${worse ? '; WORSE than the last run' : ''}',
    report: 'lost_and_found_server/${_results.path}/${report.fileName}',
  );
}

String _command(List<String> args) =>
    ['dart run bin/eval_grade.dart', ...args].join(' ');
