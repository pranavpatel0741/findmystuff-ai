// Whole claims, kept apart from search: each of the 12 owners in the search
// fixtures claims their own item, answering from memory in the words of
// their loss report, and then claims its near-identical twin (the same
// kind, colour, brand and material, told apart only by sealed details), as
// when their own item was never handed in. Questions come from the real
// selection, the real grade agent grades each answer, and the real rule
// (2 of 3, or 2 of 2; unclear never counts) decides.
//
// A twin claim that passes is a mistaken release waiting only for a staff
// signature; an owner's claim that fails sends a real owner to staff with
// nothing but their report. Both are counted, and so is each owner claiming
// again with one detail misremembered. Every claim is scored under the
// current rule (a contradicting answer fails the challenge) and under rule
// 1, the rule before it, from the same grades. Search quality is measured
// separately, by bin/eval_match.dart.
//
//   GEMINI_API_KEY=... dart run bin/eval_claims.dart
//   GEMINI_API_KEY=... dart run bin/eval_claims.dart --record <file>
//   dart run bin/eval_claims.dart --replay <file> [--show]
//
// The cases are test/fixtures/match_pairs.json, match_twins.json,
// match_lookalikes.json and claim_answers.json. A live run is saved in
// eval/results/ and compared with the last one on the same model. --record
// and --replay work as in bin/eval_grade.dart: a replay needs no key, saves
// nothing, and exits 1 if any claim comes out differently from the live
// run or asks for an answer that was never recorded.

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/claim_eval.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/replay.dart';
import 'package:lost_and_found_server/src/services/agents/run_log.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';

final _results = Directory('eval/results');

Never _usage([String? problem]) {
  if (problem != null) stderr.writeln(problem);
  stderr.writeln(
    'Usage: GEMINI_API_KEY=... dart run bin/eval_claims.dart '
    '[--record <file>]\n'
    '       dart run bin/eval_claims.dart --replay <file> [--show]',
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
  if (a.rest.isNotEmpty) _usage('No case files are taken: ${a.rest.first}');
  final replay = a.replay;
  final key = Platform.environment['GEMINI_API_KEY'];
  if (replay == null && (key == null || key.isEmpty)) _usage();
  if (replay != null && !replay.existsSync()) _usage('No ${replay.path}');

  String read(String name) => File('test/fixtures/$name').readAsStringSync();
  final pairs = EvalPair.listFromJson(read('match_pairs.json'));
  final twins = Lookalike.listFromJson(read('match_twins.json'));
  final lookalikes = Lookalike.listFromJson(read('match_lookalikes.json'));
  final said = jsonDecode(read('claim_answers.json')) as Map<String, dynamic>;
  final answers = {
    for (final MapEntry(:key, :value)
        in (said['answers'] as Map<String, dynamic>).entries)
      key: (value as Map<String, dynamic>).cast<String, String>(),
  };
  final misremembered = {
    for (final MapEntry(:key, :value)
        in (said['misremembered'] as Map<String, dynamic>).entries)
      key: (value as Map<String, dynamic>).cast<String, String>(),
  };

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

  final ClaimEvalResult r;
  try {
    r = await runClaimEval(
      agent,
      pairs,
      twins,
      answers: answers,
      otherwise: said['otherwise'] as String,
      misremembered: misremembered,
      lookalikes: lookalikes,
      onRow: (row) {
        final whose = switch (row.who) {
          'owner' => 'own item   ',
          'twin' => 'its twin   ',
          _ => 'misremember',
        };
        if (row.unverifiable) {
          stdout.writeln(
            '${row.item.padRight(20)} $whose  too few sealed details: '
            'unverifiable by challenge, staff decide',
          );
          return;
        }
        final graded = [
          for (final (i, k) in row.asked.indexed)
            '${k.name} ${row.grades[i].name}',
        ].join(', ');
        stdout.writeln(
          '${row.item.padRight(20)} $whose  '
          '${row.passed ? 'PASSED' : 'not passed'}'
          '${row.passed != row.passedUnderRule1 ? ' (rule 1: ${row.passedUnderRule1 ? 'passed' : 'not passed'})' : ''}'
          ': $graded',
        );
      },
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

  String both(String who) =>
      '${r.passed(who)} of ${r.verifiable(who)} '
      '(rule 1: ${r.passed(who, rule1: true)} of ${r.verifiable(who)})';
  stdout.writeln(
    '\nPassed the challenge, under the current rule (rule 1, before it, in '
    'brackets):\n'
    '  Owners claiming their own item: ${both('owner')}.\n'
    '  Owners claiming a near-identical twin, their own item not at the '
    'desk: ${both('twin')}; each a mistaken release if staff then sign.\n'
    '  Owners claiming their own item with one detail misremembered: '
    '${both('misremembering')}; the rest go to staff as "could not be '
    'verified".\n'
    'Unverifiable by challenge (fewer than 2 kinds of sealed detail to ask '
    'about): ${r.unverifiable} of ${r.rows.length} claims.\n'
    'Prompt ${GradeAgent.promptVersion}, model ${agent.model}.',
  );

  final report = EvalReport(
    agent: 'claims',
    model: agent.model,
    prompt: GradeAgent.promptVersion,
    at: DateTime.now(),
    skills: {
      'owner claims passed': SkillScore(
        passed: r.ownerPassed,
        total: r.ownerVerifiable,
      ),
      'twin claims refused': SkillScore(
        passed: r.twinVerifiable - r.twinPassed,
        total: r.twinVerifiable,
      ),
      'misremembering owners passed': SkillScore(
        passed: r.passed('misremembering'),
        total: r.verifiable('misremembering'),
      ),
    },
    calls: gemini?.usage.calls ?? 0,
    promptTokens: gemini?.usage.promptTokens ?? 0,
    outputTokens: gemini?.usage.outputTokens ?? 0,
    thoughtTokens: gemini?.usage.thoughtTokens ?? 0,
    cases: [for (final row in r.rows) row.toJson()],
  );
  final summary =
      'owners passed ${r.ownerPassed} of ${r.ownerVerifiable}; twin claims '
      'passed ${r.twinPassed} of ${r.twinVerifiable} (rule 1: '
      '${r.passed('twin', rule1: true)}); misremembering owners passed '
      '${r.passed('misremembering')} of ${r.verifiable('misremembering')} '
      '(rule 1: ${r.passed('misremembering', rule1: true)})';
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
      'eval': 'claims',
      'recordedAt': report.at.toUtc().toIso8601String(),
      'model': agent.model,
      'prompt': GradeAgent.promptVersion,
      'liveReport': '${_results.path}/${report.fileName}',
    });
    recording.save(file);
    stdout.writeln(
      'Recorded ${recording.answers.length} answers in ${file.path}',
    );
  }
  if (worse) exitCode = 1;
  appendRunLog(
    command: _command(args),
    result: '$summary${worse ? '; WORSE than the last run' : ''}',
    report: 'lost_and_found_server/${_results.path}/${report.fileName}',
  );
}

String _command(List<String> args) =>
    ['dart run bin/eval_claims.dart', ...args].join(' ');
