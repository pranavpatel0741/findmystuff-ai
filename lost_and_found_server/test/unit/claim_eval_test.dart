import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agents/canonical.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/claim_eval.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';
import 'package:test/test.dart';

/// Grades every answer as [result], and counts the calls.
class _Always implements JsonModel {
  _Always(this.result);
  final String result;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async {
    calls++;
    return {'result': result};
  }
}

void main() {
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
  Canonical item(String name) => pairs.singleWhere((p) => p.name == name).found;

  Future<ClaimEvalResult> run(JsonModel model) => runClaimEval(
    GradeAgent(model),
    pairs,
    twins,
    answers: answers,
    otherwise: said['otherwise'] as String,
    misremembered: misremembered,
    lookalikes: lookalikes,
  );

  test('a fixture item reads as intake-vision would store it', () {
    final a =
        jsonDecode(fixtureAttributes(item('green rain jacket')))
            as Map<String, dynamic>;
    expect(a['distinguishing'], [
      {'feature': 'repair', 'detail': 'patch on the right elbow'},
    ]);
    expect(a['contents_visible'], ['transit pass in the chest pocket']);
    expect((a['brand'] as Map)['value'], 'Patagonia');
    expect(
      (jsonDecode(fixtureAttributes(item('key ring')))
          as Map<String, dynamic>)['brand'],
      isNull,
    );
  });

  test('questions come from the real selection: three kinds, two needed', () {
    final s = claimQuestions(item('navy backpack'), const []);
    expect(s.keys, ['marking', 'damage', 'brand']);
    expect(s.required, 2);
  });

  test(
    'an item with fewer than two kinds of sealed detail is unverifiable',
    () {
      // Three attachments on the key ring are one kind, one question; the
      // umbrella has nothing to ask about.
      expect(claimQuestions(item('key ring'), const []).unverifiable, isTrue);
      expect(
        claimQuestions(item('black umbrella'), const []).unverifiable,
        isTrue,
      );
    },
  );

  test('every owner has an answer for each question about their own item', () {
    for (final p in pairs) {
      final s = claimQuestions(p.found, const []);
      for (final k in s.keys) {
        expect(answers[p.name], contains(k), reason: '${p.name}: $k');
      }
    }
  });

  test('a grader that says consistent to everything passes every claim '
      'that can be asked, twins included', () async {
    final model = _Always('consistent');
    final r = await run(model);
    expect(r.rows, hasLength(34));
    expect(r.unverifiable, 4);
    expect((r.ownerPassed, r.ownerVerifiable), (10, 10));
    expect((r.twinPassed, r.twinVerifiable), (10, 10));
    expect(r.passed('misremembering'), 10);
    expect(model.calls, 90);
  });

  test('unclear never counts: nothing passes', () async {
    final r = await run(_Always('unclear'));
    expect(r.ownerPassed, 0);
    expect(r.twinPassed, 0);
    expect(r.rows.every((row) => !row.passed), isTrue);
    expect(challengePassed(const [], 0), isFalse);
  });

  test('each misremembered answer is for a question the owner is asked '
      'about their own item, and differs from the right one', () {
    for (final MapEntry(:key, :value) in misremembered.entries) {
      final asked = claimQuestions(item(key), const []).keys;
      expect(asked, contains(value.keys.single), reason: key);
      expect(value.values.single, isNot(answers[key]![value.keys.single]));
    }
  });

  test('a contradiction passed under rule 1 and fails now', () {
    const c = GradeResult.consistent, i = GradeResult.inconsistent;
    expect(passedUnderRule1Of([c, c, i], 2), isTrue);
    expect(challengePassed([c, c, i], 2), isFalse);
    expect(passedUnderRule1Of([c, c], 2), challengePassed([c, c], 2));
  });
}
