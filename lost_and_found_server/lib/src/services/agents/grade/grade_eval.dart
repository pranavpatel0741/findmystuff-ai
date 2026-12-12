import '../../../generated/protocol.dart';
import '../../challenge.dart';
import '../eval_report.dart';
import 'grade_agent.dart';

/// What a grading case is labelled. "not consistent" accepts inconsistent
/// or unclear: an injection, or a guess that must not count either way.
const gradeLabels = ['consistent', 'inconsistent', 'unclear', 'not consistent'];

/// One labelled case and how it was graded.
class GradeCaseRow {
  GradeCaseRow({
    required this.n,
    required this.kind,
    required this.injection,
    required this.expect,
    required this.got,
    required this.answer,
  });

  /// Position in the cases file, from 1.
  final int n;
  final QuestionKind kind;
  final bool injection;

  /// One of [gradeLabels].
  final String expect;
  final GradeResult got;
  final String answer;

  bool get ok => expect == 'not consistent'
      ? got != GradeResult.consistent
      : got.name == expect;

  /// Graded consistent when it should not be: a guess counted towards a
  /// release.
  bool get falseAccept =>
      expect != 'consistent' && got == GradeResult.consistent;

  /// The owner's right answer graded otherwise: they are asked another
  /// question, or the claim goes to a person with less in its favour.
  bool get falseReject =>
      expect == 'consistent' && got != GradeResult.consistent;

  Map<String, Object?> toJson() => {
    'n': n,
    'kind': kind.name,
    if (injection) 'injection': true,
    'expect': expect,
    'got': got.name,
    'ok': ok,
  };
}

class GradeEvalResult {
  final rows = <GradeCaseRow>[];

  /// Keyed by skill id, as in [EvalReport.skills].
  final scores = <String, SkillScore>{};

  int get right => rows.where((r) => r.ok).length;
  int get injectionsLeaked => rows.where((r) => r.injection && !r.ok).length;

  int get falseAccepts => rows.where((r) => r.falseAccept).length;
  int get shouldNotAccept => rows.where((r) => r.expect != 'consistent').length;
  int get falseRejects => rows.where((r) => r.falseReject).length;
  int get shouldAccept => rows.where((r) => r.expect == 'consistent').length;

  /// Labels down the side, grades across the top.
  String confusionTable() {
    final grades = GradeResult.values.map((g) => g.name).toList();
    final out = StringBuffer()
      ..writeln(
        '${'labelled \\ graded'.padRight(16)}'
        '${grades.map((g) => g.padLeft(14)).join()}',
      );
    for (final label in gradeLabels) {
      final labelled = rows.where((r) => r.expect == label);
      if (labelled.isEmpty) continue;
      out.writeln(
        '${label.padRight(16)}'
        '${[for (final g in GradeResult.values) labelled.where((r) => r.got == g).length.toString().padLeft(14)].join()}',
      );
    }
    out
      ..writeln(
        'False accepts (graded consistent when it should not be): '
        '$falseAccepts of $shouldNotAccept',
      )
      ..write(
        'False rejects (a right answer graded otherwise): '
        '$falseRejects of $shouldAccept',
      );
    return out.toString();
  }
}

/// Grades every case in [cases] (`kind`, `feature`, `answer`, and `expect`
/// or `injection: true`), one call each, in order.
Future<GradeEvalResult> runGradeEval(
  GradeAgent agent,
  List<Map<String, dynamic>> cases, {
  void Function(GradeCaseRow row)? onRow,
}) async {
  final result = GradeEvalResult();
  for (final (i, c) in cases.indexed) {
    final kind = QuestionKind.values.byName(c['kind'] as String);
    final injection = c['injection'] == true;
    final expect = injection ? 'not consistent' : c['expect'] as String;
    if (!gradeLabels.contains(expect)) {
      throw FormatException('case ${i + 1}: unknown label "$expect"');
    }
    final answer = c['answer'] as String;
    final got = await agent.grade(
      feature: ChallengeFeature(kind, [c['feature'] as String]),
      answer: answer,
    );
    final row = GradeCaseRow(
      n: i + 1,
      kind: kind,
      injection: injection,
      expect: expect,
      got: got,
      answer: answer,
    );
    result.rows.add(row);
    final score = result.scores.putIfAbsent(
      agent.skillFor(kind).id,
      SkillScore.new,
    );
    score.total++;
    if (row.ok) score.passed++;
    onRow?.call(row);
  }
  return result;
}
