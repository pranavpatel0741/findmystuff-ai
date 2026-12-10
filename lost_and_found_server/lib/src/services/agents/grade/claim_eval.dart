import 'dart:convert';

import '../../../generated/protocol.dart';
import '../../challenge.dart';
import '../../match_eval.dart';
import '../canonical.dart';
import 'grade_agent.dart';

/// The claim eval: whole claims, not single answers. Each owner in the
/// search fixtures claims their own item, answering from memory, and then
/// claims its near-identical twin, as when their own item was never handed
/// in and the twin is the closest thing at the desk. The questions come
/// from the real selection ([challengeFeatures], [rankByDistinctiveness],
/// [selectChallenge]), each answer is graded by the real grade agent, and
/// the real pass rule ([challengePassed]) decides. A twin claim that passes
/// is a mistaken release waiting only for a staff signature. Each owner
/// also claims their own item a second time with one detail misremembered,
/// which is what a stricter rule costs. Every claim is also scored under
/// the rule before ([passedUnderRule1Of]), from the same grades.
class ClaimRow {
  ClaimRow({
    required this.item,
    required this.who,
    required this.asked,
    required this.answers,
    required this.grades,
    required this.required,
  });

  /// The [EvalPair.name] of the owner making the claim.
  final String item;

  /// "owner" for a claim on their own item, "twin" for one on its twin,
  /// "misremembering" for the owner again with one answer wrong.
  final String who;

  /// The question kinds asked, in order, and what was answered and graded.
  final List<QuestionKind> asked;
  final List<String> answers;
  final List<GradeResult> grades;

  /// Consistent answers needed; 0 when the item has too few sealed details
  /// to ask about (unverifiable by challenge).
  final int required;

  bool get unverifiable => required == 0;
  bool get passed => challengePassed(grades, required);
  bool get passedUnderRule1 => passedUnderRule1Of(grades, required);

  Map<String, Object?> toJson() => {
    'item': item,
    'who': who,
    'asked': [for (final k in asked) k.name],
    'grades': [for (final g in grades) g.name],
    'required': required,
    'passed': passed,
    'passedUnderRule1': passedUnderRule1,
  };
}

/// The pass rule until 2026-12-10: enough consistent answers, whatever
/// the others said. Kept to show what the current rule changed.
bool passedUnderRule1Of(List<GradeResult> grades, int required) =>
    required > 0 &&
    grades.where((g) => g == GradeResult.consistent).length >= required;

class ClaimEvalResult {
  final rows = <ClaimRow>[];

  Iterable<ClaimRow> _of(String who) => rows.where((r) => r.who == who);

  /// Claims by [who] that had questions to ask.
  int verifiable(String who) => _of(who).where((r) => !r.unverifiable).length;

  /// Of those, the ones that passed, under the current rule or rule 1.
  int passed(String who, {bool rule1 = false}) =>
      _of(who).where((r) => rule1 ? r.passedUnderRule1 : r.passed).length;

  int get ownerVerifiable => verifiable('owner');
  int get ownerPassed => passed('owner');
  int get twinVerifiable => verifiable('twin');
  int get twinPassed => passed('twin');
  int get unverifiable => rows.where((r) => r.unverifiable).length;
}

/// The sealed details of a fixture item as intake-vision would store them.
/// Each fixture feature is a name, a space and a detail (such as "sticker
/// faded concert sticker, lower back panel"); contents go in as seen, and
/// the brand as read off a logo.
String fixtureAttributes(Canonical found) {
  final distinguishing = <Map<String, String>>[];
  final contents = <String>[];
  for (final f in found.features) {
    final space = f.indexOf(' ');
    final feature = space < 0 ? f : f.substring(0, space);
    final detail = space < 0 ? '' : f.substring(space + 1);
    if (feature == 'contents') {
      contents.add(detail);
    } else {
      distinguishing.add({'feature': feature, 'detail': detail});
    }
  }
  return jsonEncode({
    'distinguishing': distinguishing,
    'contents_visible': contents,
    if (found.brand case final brand?)
      'brand': {
        'value': brand,
        'confidence': 0.9,
        'visible_where': 'logo on the item',
      },
  });
}

/// The questions a claim on [item] gets, with [others] the other listed
/// items (their attributes are compared for distinctiveness, as on the
/// server, within the same category).
ChallengeSelection claimQuestions(Canonical item, List<Canonical> others) {
  final category = item.category.firstOrNull;
  return selectChallenge(
    rankByDistinctiveness(
      challengeFeatures(attributes: fixtureAttributes(item)),
      [
        for (final o in others)
          if (o.category.firstOrNull == category) fixtureAttributes(o),
      ],
    ),
  );
}

/// Runs every owner's claim on their own item and on its twin, and, for
/// owners in [misremembered], on their own item again with those answers
/// in place of the right ones. [answers] holds each owner's answer by
/// question kind; [otherwise] is said to any kind they have no answer for.
/// [lookalikes] are listed too, and count for distinctiveness.
Future<ClaimEvalResult> runClaimEval(
  GradeAgent agent,
  List<EvalPair> pairs,
  List<Lookalike> twins, {
  required Map<String, Map<String, String>> answers,
  required String otherwise,
  Map<String, Map<String, String>> misremembered = const {},
  List<Lookalike> lookalikes = const [],
  void Function(ClaimRow row)? onRow,
}) async {
  final result = ClaimEvalResult();
  final listed = [
    for (final p in pairs) p.found,
    for (final l in lookalikes) l.found,
    for (final t in twins) t.found,
  ];
  for (final pair in pairs) {
    final twin = twins.firstWhere((t) => t.imitates == pair.name).found;
    final mine = answers[pair.name] ?? const <String, String>{};
    final wrong = misremembered[pair.name];
    final atDesk = [
      for (final o in listed)
        if (o != pair.found) o,
    ];
    for (final (who, item, others, said) in [
      // Both at the desk.
      ('owner', pair.found, atDesk, mine),
      // The owner's own item was never handed in.
      (
        'twin',
        twin,
        [
          for (final o in atDesk)
            if (o != twin) o,
        ],
        mine,
      ),
      // The owner again, getting one detail wrong.
      if (wrong != null)
        ('misremembering', pair.found, atDesk, {...mine, ...wrong}),
    ]) {
      final selection = claimQuestions(item, others);
      final answered = [
        for (final f in selection.features) said[f.kind.name] ?? otherwise,
      ];
      final grades = [
        for (final (i, f) in selection.features.indexed)
          await agent.grade(feature: f, answer: answered[i]),
      ];
      final row = ClaimRow(
        item: pair.name,
        who: who,
        asked: [for (final f in selection.features) f.kind],
        answers: answered,
        grades: grades,
        required: selection.required,
      );
      result.rows.add(row);
      onRow?.call(row);
    }
  }
  return result;
}
