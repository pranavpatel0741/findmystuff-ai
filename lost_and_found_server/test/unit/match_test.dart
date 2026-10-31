import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';

MatchCandidate _item(int id, List<double> text, {int day = 1}) =>
    MatchCandidate(
      itemId: id,
      intakeDate: DateTime.utc(2026, 10, day),
      text: text,
    );

void main() {
  test('the floor and weights are pinned', () {
    // Raising the floor is filtering by another name: change it only with
    // the 72-of-72 check against real embeddings.
    expect(relevanceFloor, 0.45);
    expect(unsureWeight, 0.4);
    expect((textWeight, imageWeight), (0.7, 0.3));
  });

  group('match', () {
    test('the floor is the only thing that removes an item', () {
      final ids = match(MatchQuery(text: [1, 0]), [
        _item(1, [1, 0]),
        _item(2, [1, 1]), // cos 0.71: kept
        _item(3, [0, 1]), // cos 0: below the floor
      ]);
      expect(ids.toSet(), {1, 2});
    });

    test('results come in intake-date order, not by score', () {
      final ids = match(MatchQuery(text: [1, 0]), [
        _item(1, [1, 0], day: 1), // best match, oldest
        _item(2, [1, 1], day: 20), // weaker match, newest
        _item(3, [1, 0.2], day: 10),
      ]);
      expect(ids, [2, 3, 1]);
    });

    test('a photo-only report matches on images alone', () {
      final c = MatchCandidate(
        itemId: 1,
        intakeDate: DateTime.utc(2026),
        text: [1, 0],
        image: [0, 1],
      );
      expect(match(MatchQuery(image: [0, 1]), [c]), [1]);
      expect(match(MatchQuery(image: [1, 0]), [c]), isEmpty);
    });

    test('mismatched vector sizes raise instead of scoring 0', () {
      expect(() => cosine([1, 0], [1, 0, 0]), throwsStateError);
      expect(
        () => match(MatchQuery(text: [1, 0]), [
          _item(1, [1, 0, 0]),
        ]),
        throwsStateError,
      );
    });
  });

  group('a not-sure detail', () {
    final embedder = HashingEmbedder();

    Future<double> similarityTo(String target, List<LossField> fields) async {
      final query = await lossQuery(embedder, '', fields, null);
      return relevance(
        query,
        _item(1, await embedder.text(target)),
      );
    }

    test('counts for less than a sure one', () async {
      const navy = 'colours: navy';
      final sure = await similarityTo(navy, [
        LossField(field: LossFieldType.category, value: 'backpack', sure: true),
        LossField(field: LossFieldType.colour, value: 'navy', sure: true),
      ]);
      final unsure = await similarityTo(navy, [
        LossField(field: LossFieldType.category, value: 'backpack', sure: true),
        LossField(field: LossFieldType.colour, value: 'navy', sure: false),
      ]);
      expect(unsure, lessThan(sure));
      expect(unsure, greaterThan(0));
    });
  });

  group('M4 acceptance: 12 pairs, one field corrupted at a time', () {
    late List<EvalPair> pairs;

    setUpAll(() {
      pairs = EvalPair.listFromJson(
        File('test/fixtures/match_pairs.json').readAsStringSync(),
      );
    });

    test('there are 12 pairs, each corruptible in all 6 field types', () {
      expect(pairs, hasLength(12));
      for (final p in pairs) {
        expect(p.report.keys.toSet(), LossFieldType.values.toSet());
        expect(p.wrong.keys.toSet(), LossFieldType.values.toSet());
      }
    });

    test('72 of 72 items remain in their owner\'s results', () async {
      final result = await runCorruptionEval(HashingEmbedder(), pairs);
      expect(result.misses, isEmpty);
      expect(result.retained, 72);
      // And the floor still does some work: not every item, every time.
      expect(result.averageResults, lessThan(pairs.length / 2));
    });

    test('a floor set "a bit higher" loses owners their items', () async {
      // The trap the spec warns about, made visible: this is why the floor
      // is pinned above.
      final result = await runCorruptionEval(
        HashingEmbedder(),
        pairs,
        floor: 0.6,
      );
      expect(result.passed, isFalse);
    });
  });
}
