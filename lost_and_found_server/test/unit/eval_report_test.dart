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
}
