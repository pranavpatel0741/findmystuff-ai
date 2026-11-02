import 'dart:convert';
import 'dart:io';

/// How one skill did in an eval run.
class SkillScore {
  SkillScore({this.passed = 0, this.total = 0});

  int passed;
  int total;

  double get rate => total == 0 ? 0 : passed / total;
}

/// One run of an agent eval, saved so the next run can be compared with
/// it: a change to a skill or prompt must not make any skill do worse.
class EvalReport {
  EvalReport({
    required this.agent,
    required this.model,
    required this.prompt,
    required this.at,
    required this.skills,
    this.calls = 0,
    this.promptTokens = 0,
    this.outputTokens = 0,
  });

  factory EvalReport.fromJson(Map<String, dynamic> json) => EvalReport(
    agent: json['agent'] as String,
    model: json['model'] as String,
    prompt: json['prompt'] as String,
    at: DateTime.parse(json['at'] as String),
    skills: {
      for (final MapEntry(:key, :value)
          in (json['skills'] as Map<String, dynamic>).entries)
        key: SkillScore(
          passed: value['passed'] as int,
          total: value['total'] as int,
        ),
    },
    calls: json['calls'] as int? ?? 0,
    promptTokens: json['promptTokens'] as int? ?? 0,
    outputTokens: json['outputTokens'] as int? ?? 0,
  );

  final String agent;
  final String model;
  final String prompt;
  final DateTime at;

  /// Keyed by skill id (`name@version`).
  final Map<String, SkillScore> skills;
  final int calls;
  final int promptTokens;
  final int outputTokens;

  Map<String, dynamic> toJson() => {
    'agent': agent,
    'model': model,
    'prompt': prompt,
    'at': at.toUtc().toIso8601String(),
    'skills': {
      for (final MapEntry(:key, :value) in skills.entries)
        key: {'passed': value.passed, 'total': value.total},
    },
    'calls': calls,
    'promptTokens': promptTokens,
    'outputTokens': outputTokens,
  };

  /// Skills that pass a smaller share of cases than in [previous]. Matched
  /// by skill name, so a new version is compared with the one it replaces.
  List<String> regressionsSince(EvalReport previous) {
    String nameOf(String id) => id.split('@').first;
    final before = {
      for (final e in previous.skills.entries) nameOf(e.key): e.value,
    };
    return [
      for (final e in skills.entries)
        if (before[nameOf(e.key)] case final old?
            when old.total > 0 && e.value.rate < old.rate)
          '${e.key}: ${_percent(e.value.rate)} '
              '(was ${_percent(old.rate)} in ${nameOf(e.key)})',
    ];
  }

  static String _percent(double rate) => '${(rate * 100).round()}%';

  /// The most recent saved report for [agent], if any.
  static EvalReport? latest(Directory dir, String agent) {
    if (!dir.existsSync()) return null;
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where(
              (f) =>
                  f.uri.pathSegments.last.startsWith('$agent-') &&
                  f.path.endsWith('.json'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    if (files.isEmpty) return null;
    return EvalReport.fromJson(
      jsonDecode(files.last.readAsStringSync()) as Map<String, dynamic>,
    );
  }

  /// Saves as `<dir>/<agent>-<UTC timestamp>.json`.
  File save(Directory dir) {
    dir.createSync(recursive: true);
    final stamp = at.toUtc().toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    return File('${dir.path}/$agent-$stamp.json')..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(toJson()),
    );
  }

  /// Prints a summary, compares with the previous run and returns whether
  /// any skill got worse.
  bool reportAndCompare(Directory dir, {required IOSink out}) {
    final previous = latest(dir, agent);
    for (final MapEntry(:key, :value) in skills.entries) {
      out.writeln('  $key: ${value.passed}/${value.total}');
    }
    if (calls > 0) {
      out.writeln(
        '  $calls model calls, ${promptTokens ~/ calls} prompt and '
        '${outputTokens ~/ calls} output tokens per call on average',
      );
    }
    final saved = save(dir);
    out.writeln('Saved ${saved.path}');
    if (previous == null) return false;
    final worse = regressionsSince(previous);
    for (final w in worse) {
      out.writeln('WORSE than the last run: $w');
    }
    return worse.isNotEmpty;
  }
}
