import 'dart:convert';
import 'dart:io';

/// How one skill did in an eval run.
class SkillScore {
  SkillScore({
    this.passed = 0,
    this.total = 0,
    this.invented = 0,
    this.neverHits = 0,
  });

  int passed;
  int total;

  /// Recorded details that match nothing the item is known to show, and
  /// things that must never be recorded, over all cases (vision evals).
  int invented;
  int neverHits;

  double get rate => total == 0 ? 0 : passed / total;
  double get inventedRate => total == 0 ? 0 : invented / total;
  double get neverRate => total == 0 ? 0 : neverHits / total;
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
    this.settings,
    this.calls = 0,
    this.promptTokens = 0,
    this.outputTokens = 0,
    this.thoughtTokens = 0,
    this.cases = const [],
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
          invented: value['invented'] as int? ?? 0,
          neverHits: value['neverHits'] as int? ?? 0,
        ),
    },
    settings: json['settings'] as String?,
    calls: json['calls'] as int? ?? 0,
    promptTokens: json['promptTokens'] as int? ?? 0,
    outputTokens: json['outputTokens'] as int? ?? 0,
    thoughtTokens: json['thoughtTokens'] as int? ?? 0,
    cases: [
      for (final c in json['cases'] as List? ?? const [])
        (c as Map<String, dynamic>).cast<String, Object?>(),
    ],
  );

  final String agent;
  final String model;
  final String prompt;
  final DateTime at;

  /// Keyed by skill id (`name@version`).
  final Map<String, SkillScore> skills;

  /// Anything else the run was configured with, such as photo resolution
  /// and thinking level.
  final String? settings;
  final int calls;
  final int promptTokens;
  final int outputTokens;

  /// Billed like output tokens.
  final int thoughtTokens;

  /// One row per case (what was expected and what came back), so a replay
  /// can be checked case by case and not only in total.
  final List<Map<String, Object?>> cases;

  Map<String, dynamic> toJson() => {
    'agent': agent,
    'model': model,
    'prompt': prompt,
    'at': at.toUtc().toIso8601String(),
    'skills': {
      for (final MapEntry(:key, :value) in skills.entries)
        key: {
          'passed': value.passed,
          'total': value.total,
          if (value.invented > 0) 'invented': value.invented,
          if (value.neverHits > 0) 'neverHits': value.neverHits,
        },
    },
    'settings': ?settings,
    'calls': calls,
    'promptTokens': promptTokens,
    'outputTokens': outputTokens,
    'thoughtTokens': thoughtTokens,
    if (cases.isNotEmpty) 'cases': cases,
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
        if (before[nameOf(e.key)] case final old? when old.total > 0) ...[
          if (e.value.rate < old.rate)
            '${e.key}: ${_percent(e.value.rate)} '
                '(was ${_percent(old.rate)} in ${nameOf(e.key)})',
          if (e.value.inventedRate > old.inventedRate)
            '${e.key}: ${e.value.invented} invented details in '
                '${e.value.total} cases (was ${old.invented} in ${old.total})',
          if (e.value.neverRate > old.neverRate)
            '${e.key}: ${e.value.neverHits} never-record hits '
                '(was ${old.neverHits})',
        ],
    ];
  }

  /// Where this report and [live] disagree: each skill's counts and, when
  /// both have them, each case. Empty when a replay reproduced its live
  /// run.
  List<String> differencesFrom(EvalReport live) {
    String counts(SkillScore? s) =>
        s == null ? 'absent' : '${s.passed}/${s.total}';
    final names = {...live.skills.keys, ...skills.keys}.toList()..sort();
    return [
      for (final name in names)
        if (counts(skills[name]) != counts(live.skills[name]))
          '$name: ${counts(skills[name])} (live run ${counts(live.skills[name])})',
      if (cases.isNotEmpty && live.cases.isNotEmpty) ...[
        if (cases.length != live.cases.length)
          '${cases.length} cases (live run ${live.cases.length})',
        for (final (i, c) in cases.indexed)
          if (i < live.cases.length &&
              jsonEncode(c) != jsonEncode(live.cases[i]))
            'case ${i + 1}: ${jsonEncode(c)} (live run ${jsonEncode(live.cases[i])})',
      ],
    ];
  }

  static String _percent(double rate) => '${(rate * 100).round()}%';

  /// The most recent saved report for [agent] on [model] with [settings],
  /// if any. Runs on different models or settings are compared separately:
  /// trying a cheaper setup must not become the bar a skill change is
  /// measured against.
  static EvalReport? latest(
    Directory dir,
    String agent, {
    String? model,
    String? settings,
  }) {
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
    final reports =
        [
          for (final f in files)
            EvalReport.fromJson(
              jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
            ),
        ].where(
          (r) => model == null || (r.model == model && r.settings == settings),
        );
    return reports.lastOrNull;
  }

  /// `<agent>-<UTC timestamp>.json`.
  String get fileName =>
      '$agent-${at.toUtc().toIso8601String().replaceAll(RegExp(r'[:.]'), '-')}'
      '.json';

  /// Saves as `<dir>/`[fileName].
  File save(Directory dir) {
    dir.createSync(recursive: true);
    return File('${dir.path}/$fileName')..writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(toJson()),
    );
  }

  /// Prints a summary, compares with the previous run and returns whether
  /// any skill got worse.
  bool reportAndCompare(Directory dir, {required IOSink out}) {
    final previous = latest(
      dir,
      agent,
      model: model,
      settings: settings,
    );
    for (final MapEntry(:key, :value) in skills.entries) {
      out.writeln('  $key: ${value.passed}/${value.total}');
    }
    if (calls > 0) {
      out.writeln(
        '  $calls model calls, per call on average: '
        '${promptTokens ~/ calls} prompt, ${outputTokens ~/ calls} output and '
        '${thoughtTokens ~/ calls} thinking tokens',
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
