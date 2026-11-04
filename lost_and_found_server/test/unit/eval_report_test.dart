import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/eval_report.dart';
import 'package:test/test.dart';

void main() {
  EvalReport report(Map<String, (int, int)> scores, {DateTime? at}) =>
      EvalReport(
        agent: 'grade',
        model: 'm',
        prompt: 'grade/1',
        at: at ?? DateTime.utc(2026, 11, 1),
        skills: {
          for (final MapEntry(:key, value: (passed, total)) in scores.entries)
            key: SkillScore(passed: passed, total: total),
        },
      );

  test('a skill that passes fewer cases than last time is a regression', () {
    final before = report({'grade-damage@1': (3, 3), 'grade-brand@1': (2, 3)});
    final after = report({'grade-damage@1': (2, 3), 'grade-brand@1': (3, 3)});
    final worse = after.regressionsSince(before);
    expect(worse, hasLength(1));
    expect(worse.single, startsWith('grade-damage@1: 67%'));
  });

  test('a new version is compared with the one it replaces', () {
    final before = report({'grade-damage@1': (3, 3)});
    final after = report({'grade-damage@2': (1, 3)});
    expect(after.regressionsSince(before).single, contains('grade-damage@2'));
  });

  test('more invented details or never-record hits is a regression', () {
    EvalReport vision(int invented, int neverHits) => EvalReport(
      agent: 'intake-vision',
      model: 'm',
      prompt: 'intake-vision/5',
      at: DateTime.utc(2026, 11, 4),
      skills: {
        'intake-vision-keys@2': SkillScore(
          passed: 2,
          total: 2,
          invented: invented,
          neverHits: neverHits,
        ),
      },
    );
    expect(
      vision(1, 0).regressionsSince(vision(0, 0)).single,
      contains('invented'),
    );
    expect(
      vision(0, 1).regressionsSince(vision(0, 0)).single,
      contains('never-record'),
    );
    expect(vision(0, 0).regressionsSince(vision(1, 1)), isEmpty);
    final back = EvalReport.fromJson(vision(2, 1).toJson());
    expect(back.skills.values.single.invented, 2);
    expect(back.skills.values.single.neverHits, 1);
  });

  test('a brand-new skill has nothing to regress from', () {
    final before = report({'grade-damage@1': (3, 3)});
    final after = report({'grade-damage@1': (3, 3), 'grade-new@1': (0, 2)});
    expect(after.regressionsSince(before), isEmpty);
  });

  test('saved runs round-trip and the latest one is found', () {
    final dir = Directory.systemTemp.createTempSync('evals');
    addTearDown(() => dir.deleteSync(recursive: true));
    report({'grade-damage@1': (1, 3)}, at: DateTime.utc(2026, 10, 1)).save(dir);
    report({'grade-damage@1': (3, 3)}, at: DateTime.utc(2026, 11, 1)).save(dir);

    final latest = EvalReport.latest(dir, 'grade')!;
    expect(latest.at, DateTime.utc(2026, 11, 1));
    expect(latest.skills['grade-damage@1']!.passed, 3);
    expect(EvalReport.latest(dir, 'intake-vision'), isNull);
  });

  test('runs on another model are compared separately', () {
    final dir = Directory.systemTemp.createTempSync('evals');
    addTearDown(() => dir.deleteSync(recursive: true));
    report({'grade-damage@1': (3, 3)}, at: DateTime.utc(2026, 10, 1)).save(dir);
    EvalReport(
      agent: 'grade',
      model: 'cheaper',
      prompt: 'grade/1',
      at: DateTime.utc(2026, 11, 1),
      skills: {'grade-damage@1': SkillScore(passed: 1, total: 3)},
    ).save(dir);

    expect(
      EvalReport.latest(dir, 'grade', model: 'm')!.skills.values.single.passed,
      3,
    );
    expect(EvalReport.latest(dir, 'grade', model: 'cheaper')!.model, 'cheaper');
    expect(EvalReport.latest(dir, 'grade', model: 'unknown'), isNull);
  });

  test('runs with other settings are compared separately', () {
    final dir = Directory.systemTemp.createTempSync('evals');
    addTearDown(() => dir.deleteSync(recursive: true));
    EvalReport vision(String resolution, int passed, DateTime at) => EvalReport(
      agent: 'intake-vision',
      model: 'm',
      prompt: 'intake-vision/3',
      at: at,
      settings: '$resolution photos',
      skills: {'intake-vision-keys@1': SkillScore(passed: passed, total: 3)},
      calls: 3,
      thoughtTokens: 90,
    );
    vision('medium', 3, DateTime.utc(2026, 10, 1)).save(dir);
    vision('low', 1, DateTime.utc(2026, 11, 1)).save(dir);

    final medium = EvalReport.latest(
      dir,
      'intake-vision',
      model: 'm',
      settings: 'medium photos',
    )!;
    expect(medium.skills.values.single.passed, 3);
    expect(medium.thoughtTokens, 90);
    expect(
      vision(
        'medium',
        2,
        DateTime.utc(2026, 11, 2),
      ).reportAndCompare(dir, out: _Discard()),
      isTrue,
      reason: '2/3 is worse than the medium run, though better than low',
    );
  });
}

/// Swallows the summary a report prints.
class _Discard implements IOSink {
  @override
  void writeln([Object? object = '']) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
