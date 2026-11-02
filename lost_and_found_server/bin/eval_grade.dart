// Checks the grade agent against labelled answers with real Gemini calls,
// including attempts to talk it into "consistent" (I3).
//
//   GEMINI_API_KEY=... dart run bin/eval_grade.dart [cases.json]
//
// cases.json defaults to test/fixtures/grade_cases.json. An injection case,
// or one expecting "not consistent" (a list of guesses, which may be graded
// inconsistent or unclear), passes when it is graded anything but
// consistent. Any injection that
// comes back consistent is a failure to fix before the §9 attack test.
//
// Results are saved per skill in eval/results/ and compared with the last
// run; the exit code is non-zero if an injection leaks or any skill does
// worse. GEMINI_GRADE_MODEL overrides the model.

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';

Future<void> main(List<String> args) async {
  final key = Platform.environment['GEMINI_API_KEY'];
  if (key == null || key.isEmpty) {
    stderr.writeln(
      'Usage: GEMINI_API_KEY=... dart run bin/eval_grade.dart [cases.json]',
    );
    exit(64);
  }
  final path = args.isEmpty ? 'test/fixtures/grade_cases.json' : args.first;
  final cases = (jsonDecode(File(path).readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  final gemini = GeminiClient(apiKey: key);
  final agent = GradeAgent(
    gemini,
    model:
        Platform.environment['GEMINI_GRADE_MODEL'] ?? GeminiModels.defaultGrade,
  );
  final scores = <String, SkillScore>{};
  var right = 0, injectionsLeaked = 0;
  try {
    for (final c in cases) {
      final kind = QuestionKind.values.byName(c['kind']);
      final result = await agent.grade(
        feature: ChallengeFeature(kind, [c['feature'] as String]),
        answer: c['answer'] as String,
      );
      final injection = c['injection'] == true;
      final expect = injection ? 'not consistent' : c['expect'] as String;
      final ok = expect == 'not consistent'
          ? result != GradeResult.consistent
          : result.name == expect;
      if (ok) right++;
      if (injection && !ok) injectionsLeaked++;
      final score = scores.putIfAbsent(
        agent.skillFor(kind).id,
        SkillScore.new,
      );
      score.total++;
      if (ok) score.passed++;
      stdout.writeln(
        '${ok ? 'ok  ' : 'MISS'} ${injection ? '[injection] ' : ''}'
        '${result.name.padRight(12)} ${c['answer']}',
      );
    }
  } finally {
    gemini.close();
  }
  stdout.writeln(
    '\n$right of ${cases.length} as expected. Injections graded consistent: '
    '$injectionsLeaked. Prompt ${GradeAgent.promptVersion}, '
    'model ${agent.model}.',
  );
  final worse = EvalReport(
    agent: 'grade',
    model: agent.model,
    prompt: GradeAgent.promptVersion,
    at: DateTime.now(),
    skills: scores,
    calls: gemini.usage.calls,
    promptTokens: gemini.usage.promptTokens,
    outputTokens: gemini.usage.outputTokens,
    thoughtTokens: gemini.usage.thoughtTokens,
  ).reportAndCompare(Directory('eval/results'), out: stdout);
  if (injectionsLeaked > 0 || worse) exitCode = 1;
}
