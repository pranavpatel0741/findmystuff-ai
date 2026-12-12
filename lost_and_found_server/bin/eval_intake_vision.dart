// M3 acceptance run: intake-vision and blur-view on real items.
//
//   GEMINI_API_KEY=... dart run bin/eval_intake_vision.dart <items-dir> <out-dir>
//
// <items-dir> has one folder per item, holding its 3-5 photos (.jpg/.png),
// optionally category.txt with the finder's category tap (for example
// "Bag/Backpack") and note.txt with what the finder wrote. For each item this writes <out-dir>/<item>/attributes.json
// and <out-dir>/<item>/public.jpg, the blurred image for the human blur test,
// and prints whether intake-vision found at least 3 distinguishing features.
//
// Results are saved per skill in eval/results/ and compared with the last
// run; the exit code is non-zero if any skill does worse.
// GEMINI_VISION_MODEL overrides the model, GEMINI_VISION_RESOLUTION (low,
// medium or high) the detail each photo is sent at and GEMINI_VISION_THINKING
// (minimal, low, medium or high) how long the model may think. See
// eval/README.md for the photos.

import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/expected.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/agents/run_log.dart';
import 'package:lost_and_found_server/src/services/blur_view.dart';

const _target = 3;

Future<void> main(List<String> args) async {
  final key = Platform.environment['GEMINI_API_KEY'];
  if (args.length != 2 || key == null || key.isEmpty) {
    stderr.writeln(
      'Usage: GEMINI_API_KEY=... dart run bin/eval_intake_vision.dart '
      '<items-dir> <out-dir>',
    );
    exit(64);
  }

  final items = Directory(args[0]).listSync().whereType<Directory>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final out = Directory(args[1])..createSync(recursive: true);
  final gemini = GeminiClient(apiKey: key);
  final settings = GeminiModels.from({
    'geminiVisionModel': ?Platform.environment['GEMINI_VISION_MODEL'],
    'geminiVisionResolution': ?Platform.environment['GEMINI_VISION_RESOLUTION'],
    'geminiVisionThinking': ?Platform.environment['GEMINI_VISION_THINKING'],
  });
  final agent = IntakeVisionAgent(
    gemini,
    model: settings.vision,
    resolution: settings.visionResolution,
    thinking: settings.visionThinking,
  );
  final setup =
      '${agent.resolution.name} photos, ${agent.thinking.name} thinking';
  final scores = <String, SkillScore>{};
  var passed = 0;

  try {
    for (final dir in items) {
      final name = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final photos =
          dir
              .listSync()
              .whereType<File>()
              .where(
                (f) => RegExp(
                  r'\.(jpe?g|png)$',
                  caseSensitive: false,
                ).hasMatch(f.path),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      final categoryFile = File('${dir.path}/category.txt');
      final category = categoryFile.existsSync()
          ? categoryFile.readAsStringSync().trim()
          : 'Other';

      final bytes = [for (final p in photos) p.readAsBytesSync()];
      final noteFile = File('${dir.path}/note.txt');
      final attributes = await agent.analyze(
        bytes,
        category: category,
        finderNote: noteFile.existsSync()
            ? noteFile.readAsStringSync().trim()
            : null,
      );
      final features = attributes.distinguishing.length;
      final expectedFile = File('${dir.path}/expected.json');
      final check = expectedFile.existsSync()
          ? ExpectedDetails.parse(
              expectedFile.readAsStringSync(),
            ).check(attributes)
          : null;
      final ok = check?.passed ?? features >= _target;
      if (ok) passed++;
      final score = scores.putIfAbsent(
        agent.skillFor(category).id,
        SkillScore.new,
      );
      score.total++;
      if (ok) score.passed++;
      score.invented += check?.invented ?? 0;
      score.neverHits += check?.neverHits ?? 0;

      final itemOut = Directory('${out.path}/$name')..createSync();
      File('${itemOut.path}/attributes.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(attributes.toJson()),
      );
      final safe = [
        for (final (i, b) in bytes.indexed)
          if (!attributes.piiFrames.contains(i)) b,
      ];
      if (safe.isNotEmpty) {
        File(
          '${itemOut.path}/public.jpg',
        ).writeAsBytesSync(blurForPublic(safe.first));
      }

      stdout.writeln(
        '${ok ? 'PASS' : 'FAIL'}  $name: $features distinguishing features'
        '${check == null ? '' : ' ($check)'}'
        '${noteFile.existsSync() ? ', ${attributes.finderReported.length} '
                  'from the note' : ''}'
        '${attributes.unverifiable ? ' (unverifiable)' : ''}'
        '${attributes.piiDetected ? ', PII in frames ${attributes.piiFrames}' : ''}',
      );
    }
  } finally {
    gemini.close();
  }

  stdout.writeln(
    '\n$passed of ${items.length} items passed (with expected.json: the '
    'known details found and nothing invented; without: at least $_target '
    'distinguishing features). Prompt ${IntakeVisionAgent.promptVersion}, '
    'model ${agent.model}, $setup.',
  );
  stdout.writeln('Blurred images for the human test are in ${out.path}.');
  final report = EvalReport(
    agent: 'intake-vision',
    model: agent.model,
    prompt: IntakeVisionAgent.promptVersion,
    at: DateTime.now(),
    skills: scores,
    settings: setup,
    calls: gemini.usage.calls,
    promptTokens: gemini.usage.promptTokens,
    outputTokens: gemini.usage.outputTokens,
    thoughtTokens: gemini.usage.thoughtTokens,
  );
  final worse = report.reportAndCompare(
    Directory('eval/results'),
    out: stdout,
  );
  if (worse) exitCode = 1;
  appendRunLog(
    command: ['dart run bin/eval_intake_vision.dart', ...args].join(' '),
    result:
        '$passed of ${items.length} items passed'
        '${worse ? '; WORSE than the last run' : ''}',
    report: 'lost_and_found_server/eval/results/${report.fileName}',
  );
}
