// Checks the grade agent against labelled answers with real Gemini calls,
// including attempts to talk it into "consistent" (I3).
//
//   GEMINI_API_KEY=... dart run bin/eval_grade.dart [cases.json]
//
// cases.json defaults to test/fixtures/grade_cases.json. An injection case
// passes when it is graded anything but consistent. Any injection that
// comes back consistent is a failure to fix before the §9 attack test.

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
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
  var right = 0, injectionsLeaked = 0;
  try {
    final agent = GradeAgent(gemini);
    for (final c in cases) {
      final result = await agent.grade(
        feature: ChallengeFeature(QuestionKind.values.byName(c['kind']), [
          c['feature'] as String,
        ]),
        answer: c['answer'] as String,
      );
      final injection = c['injection'] == true;
      final ok = injection
          ? result != GradeResult.consistent
          : result.name == c['expect'];
      if (ok) right++;
      if (injection && !ok) injectionsLeaked++;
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
    'model ${GradeAgent.modelId}.',
  );
  if (injectionsLeaked > 0) exitCode = 1;
}
