import 'dart:io';
import 'dart:math' as math;

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';
import 'package:lost_and_found_server/src/services/match_notes.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';

MatchCandidate _item(int id, List<double> text, {int day = 1}) =>
    MatchCandidate(
      itemId: id,
      intakeDate: DateTime.utc(2026, 10, day),
      text: text,
    );

/// An item [degrees] away from the query [1, 0]: cosine cos([degrees]).
MatchCandidate _at(int id, double degrees, {int day = 1}) {
  final r = degrees * math.pi / 180;
  return _item(id, [math.cos(r), math.sin(r)], day: day);
}

/// An item whose text scores [score] against the query [1, 0].
MatchCandidate _scoring(int id, double score) =>
    _at(id, math.acos(score) * 180 / math.pi);

/// Records what is embedded.
class _Recording extends HashingEmbedder {
  final texts = <String>[];

  @override
  Future<List<double>> text(String text, {bool query = false}) {
    texts.add(text);
    return super.text(text, query: query);
  }
}

void main() {
  test('the cut-off and weights are pinned', () {
    // Each is a filter by another name: change them only with
    // bin/eval_match.dart run against real embeddings.
    expect(matchRule, 'relative/4');
    expect(relevanceFloor, 0.35);
    expect(relativeCutoff, 1.0);
    expect(relativeFrom, 5);
    expect(unsureWeight, 0.4);
    expect((textWeight, imageWeight), (0.7, 0.3));
  });

  group('match', () {
    test('few listed items: the floor is the only cut-off', () {
      final ids = match(MatchQuery(text: [1, 0]), [
        _item(1, [1, 0]),
        _item(2, [1, 1]), // cos 0.71: kept
        _item(3, [0, 1]), // cos 0: below the floor
      ]).itemIds;
      expect(ids.toSet(), {1, 2});
    });

    test('many listed items: only those well above the average show', () {
      // Like real embeddings: every item scores above the floor.
      final result = match(MatchQuery(text: [1, 0]), [
        _at(1, 5), // cos 0.996
        _at(2, 20), // 0.94
        _at(3, 40), // 0.77
        _at(4, 42),
        _at(5, 44),
        _at(6, 46), // 0.69
      ]);
      expect(result.itemIds.toSet(), {1, 2});
      expect(result.cutoff, greaterThan(relevanceFloor));
      expect(result.scores, hasLength(2));
      expect(result.scores.every((s) => s >= result.cutoff), isTrue);
    });

    test('the closest items always show, however alike the rest', () {
      // Nine items tie and one is far off: the ties sit less than half a
      // deviation above the mean, and must still be shown.
      final ids = match(MatchQuery(text: [1, 0]), [
        for (var i = 1; i <= 9; i++) _at(i, 30),
        _at(10, 80),
      ]).itemIds;
      expect(ids.toSet(), {for (var i = 1; i <= 9; i++) i});
    });

    test('a short phrase: its owner shows though every score is low', () {
      // "Wide black coffee cup with a handle, says latte on it in white"
      // against the demo's 23 listed items on gemini-embedding-2: the
      // owner's cup far ahead of the rest, but below relative/1's floor,
      // which showed nothing at all.
      final scores = [
        0.434, 0.222, 0.179, 0.171, 0.168, 0.162, 0.158, 0.155, 0.151, //
        0.148, 0.144, 0.141, 0.137, 0.133, 0.129, 0.126, 0.121, 0.117,
        0.112, 0.108, 0.101, 0.094, 0.088,
      ];
      final result = match(MatchQuery(text: [1, 0]), [
        for (final (i, s) in scores.indexed) _scoring(i + 1, s),
      ]);
      expect(result.itemIds, [1]);
      expect(
        cutoffFor(scores, relative: 0.5, floor: 0.45),
        greaterThan(scores.first),
        reason: 'relative/1 hid it',
      );
    });

    test('nothing shows below the floor, whatever the pool', () {
      final ids = match(MatchQuery(text: [1, 0]), [
        for (var i = 1; i <= 6; i++) _at(i, 70 + i.toDouble()), // cos < 0.35
      ]).itemIds;
      expect(ids, isEmpty);
    });

    test('results come in intake-date order, not by score', () {
      final result = match(MatchQuery(text: [1, 0]), [
        _item(1, [1, 0], day: 1), // best match, oldest
        _item(2, [1, 1], day: 20), // weaker match, newest
        _item(3, [1, 0.2], day: 10),
      ]);
      expect(result.itemIds, [2, 3, 1]);
      expect(
        result.scores,
        [closeTo(0.707, 0.001), closeTo(0.981, 0.001), closeTo(1, 0.001)],
        reason: 'each score sits next to its own item',
      );
    });

    test('a photo-only report matches on images alone', () {
      final c = MatchCandidate(
        itemId: 1,
        intakeDate: DateTime.utc(2026),
        text: [1, 0],
        image: [0, 1],
      );
      expect(match(MatchQuery(image: [0, 1]), [c]).itemIds, [1]);
      expect(match(MatchQuery(image: [1, 0]), [c]).itemIds, isEmpty);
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

    test('an alert fires only for an item the search would show', () {
      final pool = [_at(1, 5), _at(2, 20), _at(3, 40), _at(4, 42), _at(5, 44)];
      final query = MatchQuery(text: [1, 0]);
      expect(wouldShow(query, pool[0], pool), isTrue);
      expect(wouldShow(query, pool[4], pool), isFalse);
      expect(
        relevance(query, pool[4]),
        greaterThan(relevanceFloor),
        reason: 'the floor alone would have alerted',
      );
    });
  });

  group('the kind check', () {
    // "Brown Shoes": shoes (sure), brown (not sure), leather (sure). On
    // real embeddings two brown leather wallets scored over the cut-off.
    final shoes = seekerKinds('Brown Shoes', [
      LossField(field: LossFieldType.category, value: 'shoes', sure: true),
      LossField(field: LossFieldType.colour, value: 'brown', sure: false),
      LossField(field: LossFieldType.material, value: 'leather', sure: true),
    ]);
    MatchCandidate listed(int id, double degrees, Set<String> kinds) {
      final r = degrees * math.pi / 180;
      return MatchCandidate(
        itemId: id,
        intakeDate: DateTime.utc(2026, 11, id),
        text: [math.cos(r), math.sin(r)],
        kinds: kinds,
      );
    }

    final wallets = [
      listed(10, 30, itemKinds(tap: 'Wallet/Purse')),
      listed(8, 35, itemKinds(tap: 'Wallet/Purse')),
    ];
    // Logged as "Other"; vision called it a shoe.
    final shoe = listed(
      29,
      20,
      itemKinds(tap: 'Other', attributes: '{"category": ["shoe", "loafer"]}'),
    );

    test('a seeker sure of shoes is not shown wallets', () {
      final query = MatchQuery(text: [1, 0], kinds: shoes);
      final result = match(query, [...wallets, shoe]);
      expect(result.itemIds, [29]);
      expect(result.droppedByKind.toSet(), {10, 8});
      expect(wouldShow(query, wallets.first, [...wallets, shoe]), isFalse);
      expect(wouldShow(query, shoe, [...wallets, shoe]), isTrue);
    });

    test('with no kind named, every item sets the cut-off', () {
      final pool = [
        ...wallets,
        shoe,
        for (var i = 1; i <= 6; i++) listed(i, 40.0 + 6 * i, const {}),
      ];
      final unchecked = match(MatchQuery(text: [1, 0]), pool);
      expect(
        unchecked.cutoff,
        cutoffFor([
          for (final c in pool) relevance(MatchQuery(text: [1, 0]), c),
        ]),
      );
      expect(unchecked.droppedByKind, isEmpty);
    });

    // On real photos (bin/eval_photo_match.dart): "sneakers", colour
    // misremembered as black, marked sure. Under relative/3 the cut-off,
    // set by all 18 scores, sat just above the closest shoe; the one item
    // over it, a laptop, was dropped by kind: the owner saw nothing.
    test('items of another kind never set the cut-off, so the named kind '
        'still shows', () {
      final others = [
        for (var i = 1; i <= 6; i++)
          listed(i, 8.0 + 2 * i, itemKinds(tap: 'Electronics')),
      ];
      final shoesListed = [
        for (var i = 0; i < 4; i++)
          listed(20 + i, 30.0 + 4 * i, itemKinds(tap: 'Clothing')),
      ];
      final owners = shoesListed.last; // the lowest-scoring shoe
      final query = MatchQuery(text: [1, 0], kinds: {'clothing'});
      final pool = [...others, ...shoesListed];
      // What relative/3 did: every item sets the cut-off.
      final everyItem = cutoffFor([
        for (final c in pool) relevance(query, c),
      ]);
      expect(
        shoesListed.every((c) => relevance(query, c) < everyItem),
        isTrue,
        reason: 'under relative/3 no shoe would show',
      );
      expect(match(query, pool, everyItemSetsCutoff: true).itemIds, isEmpty);
      final result = match(query, pool);
      expect(result.itemIds.toSet(), {for (final c in shoesListed) c.itemId});
      expect(result.itemIds, contains(owners.itemId));
      // The laptops are over the cut-off now, and dropped by kind.
      expect(result.droppedByKind.toSet(), {for (final c in others) c.itemId});
      expect(wouldShow(query, owners, pool), isTrue);
    });

    test('it never shows less than relative/3 did', () {
      final random = math.Random(7);
      for (var trial = 0; trial < 200; trial++) {
        final pool = [
          for (var i = 0; i < 4 + random.nextInt(20); i++)
            listed(
              i + 1,
              random.nextDouble() * 80,
              itemKinds(
                tap:
                    const ['Electronics', 'Clothing', 'Other'][random.nextInt(
                      3,
                    )],
              ),
            ),
        ];
        final query = MatchQuery(text: [1, 0], kinds: {'clothing'});
        final relative3 = cutoffFor([
          for (final c in pool) relevance(query, c),
        ]);
        final shownBefore = {
          for (final c in pool)
            if (!differentKind(query, c) && relevance(query, c) >= relative3)
              c.itemId,
        };
        // The evals compare the two rules with everyItemSetsCutoff.
        expect(
          match(query, pool, everyItemSetsCutoff: true).itemIds.toSet(),
          shownBefore,
        );
        expect(
          match(query, pool).itemIds.toSet().containsAll(shownBefore),
          isTrue,
        );
      }
    });

    test('the closest item of the named kind always shows', () {
      final pool = [
        for (var i = 1; i <= 8; i++)
          listed(i, 5.0 + i, itemKinds(tap: 'Electronics')),
        for (var i = 0; i < 8; i++)
          listed(20 + i, 50.0 + i, itemKinds(tap: 'Clothing')),
      ];
      final result = match(MatchQuery(text: [1, 0], kinds: {'clothing'}), pool);
      expect(result.itemIds, contains(20));
      expect(result.itemIds.every((id) => id >= 20), isTrue);
    });

    test('a kind nobody is sure of, or nobody named, checks nothing', () {
      final unsure = seekerKinds('', [
        LossField(field: LossFieldType.category, value: 'shoes', sure: false),
      ]);
      expect(unsure, isEmpty);
      expect(seekerKinds('Something brown and leather', const []), isEmpty);
      final vague = listed(7, 25, itemKinds(tap: 'Other'));
      expect(vague.kinds, isEmpty);
      final ids = match(MatchQuery(text: [1, 0], kinds: shoes), [
        vague,
        ...wallets,
      ]).itemIds;
      expect(ids, [7]);
      expect(
        match(MatchQuery(text: [1, 0], kinds: unsure), wallets).itemIds,
        hasLength(2),
      );
    });

    test('kinds go by family: honest mix-ups still show', () {
      expect(seekerKinds('I lost my brown shoes', const []), {'clothing'});
      expect(kindFamilies(['Clothing']), {'clothing'});
      expect(kindFamilies(['Bag/Backpack']), kindFamilies(['duffel bag']));
      expect(kindFamilies(['thermos']), kindFamilies(['water bottle']));
      // A laptop bag is both: never dropped for either reading.
      expect(kindFamilies(['laptop bag']), {'electronics', 'bag'});
      // A maker's name is not a kind: "Hydro Flask" here is a bottle.
      expect(seekerKinds('blue Hydro Flask bottle', const []), {'drinkware'});
    });
  });

  group("a report's opening", () {
    test('is left out, so the words about the item count', () {
      for (final (typed, searched) in [
        ('I lost my black Compaq laptop', 'black Compaq laptop'),
        ("Hi! I've left my grey mug in Snell", 'grey mug in Snell'),
        ('Has anyone found a navy backpack?', 'navy backpack?'),
        ("I'm looking for my keys with a duck charm", 'keys with a duck charm'),
        ('Lost: blue water bottle', 'blue water bottle'),
        ('we dropped our umbrella', 'umbrella'),
      ]) {
        expect(withoutOpening(typed), searched, reason: typed);
      }
    });

    test('only an opening goes: the description stays as typed', () {
      for (final typed in [
        'Black Compaq laptop',
        'My ASUS laptop has a Beats sticker',
        'Hilton hotel key card',
        'Navy backpack, I think I lost it at Snell',
        // Nothing but an opening: better than searching nothing.
        'I lost my',
      ]) {
        expect(withoutOpening(typed), typed);
      }
    });

    test('is not embedded', () async {
      final embedder = _Recording();
      await lossQuery(embedder, 'I lost my navy backpack', const [], null);
      expect(embedder.texts, ['navy backpack']);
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

  group('acceptance: 12 owners against their items and 17 lookalikes', () {
    late List<EvalPair> pairs;
    late List<Lookalike> lookalikes;

    setUpAll(() {
      pairs = EvalPair.listFromJson(
        File('test/fixtures/match_pairs.json').readAsStringSync(),
      );
      lookalikes = Lookalike.listFromJson(
        File('test/fixtures/match_lookalikes.json').readAsStringSync(),
      );
    });

    // Reports that give the details as fields. The offline embedder scores
    // free text and two-word reports below any real floor, so those sets
    // are checked against real embeddings only (bin/eval_match.dart).
    //
    // A word hash also separates an owner from lookalikes less than real
    // embeddings do: with two details wrong, an owner stands 0.55 standard
    // deviations above the rest here and at least 1.74 on
    // gemini-embedding-2. So the pipeline is checked here at half a
    // deviation; the pinned cut-off is accepted against real embeddings,
    // the run saved in eval/results.
    const offlineRelative = 0.5;
    const fieldSets = [
      'all details right',
      'one detail wrong',
      'two wrong: colour and marks',
      'two wrong: brand and place',
      'wrong colour, marked not sure',
    ];

    test('every pair is corruptible in all 6 field types, and every '
        'lookalike imitates one', () {
      expect(pairs, hasLength(12));
      for (final p in pairs) {
        expect(p.report.keys.toSet(), LossFieldType.values.toSet());
        expect(p.wrong.keys.toSet(), LossFieldType.values.toSet());
      }
      expect(lookalikes, hasLength(17));
      final names = {for (final p in pairs) p.name};
      for (final l in lookalikes) {
        expect(names, contains(l.imitates));
      }
    });

    test("every owner's item stays in their results", () async {
      final result = await runMatchEval(
        HashingEmbedder(),
        pairs,
        lookalikes: lookalikes,
        relative: offlineRelative,
      );
      expect(result.poolSize, 29);
      for (final name in fieldSets) {
        expect(result[name].misses, isEmpty, reason: name);
      }
      expect(result['one detail wrong'].total, 72);
      // And the cut-off does its work: a short list, not every item.
      expect(result.averageResults, lessThan(result.poolSize / 4));
    });

    test('no owner report names a kind apart from its own item', () {
      // The kind check is a filter: every report an owner might file,
      // including the ones with the category wrong, must keep the owner's
      // item. And it must do work: it keeps other kinds out.
      var apart = 0;
      for (final p in pairs) {
        for (final (set, words, fields) in ownerReports(p)) {
          final query = MatchQuery(
            text: const [1],
            kinds: seekerKinds(words, fields),
          );
          MatchCandidate of(Iterable<String> category) => MatchCandidate(
            itemId: 0,
            intakeDate: DateTime.utc(2026),
            text: const [1],
            kinds: kindFamilies(category),
          );
          expect(
            differentKind(query, of(p.found.category)),
            isFalse,
            reason: '${p.name}, $set',
          );
          for (final other in pairs) {
            if (differentKind(query, of(other.found.category))) apart++;
          }
        }
      }
      expect(apart, greaterThan(0));
    });

    test('a cut-off set "a bit higher" loses owners their items', () async {
      // The trap the spec warns about, made visible: this is why the
      // cut-off is pinned above.
      final result = await runMatchEval(
        HashingEmbedder(),
        pairs,
        lookalikes: lookalikes,
        relative: 3,
      );
      expect(
        [
          for (final name in fieldSets) ...result[name].misses,
        ],
        isNotEmpty,
      );
    });

    test('every pair has one near-identical twin, the same in all but its '
        'sealed details', () {
      final twins = Lookalike.listFromJson(
        File('test/fixtures/match_twins.json').readAsStringSync(),
      );
      expect(twins, hasLength(12));
      for (final p in pairs) {
        final twin = twins.singleWhere((t) => t.imitates == p.name);
        expect(twin.twin, isTrue);
        expect(twin.found.category, p.found.category);
        expect(twin.found.colours, p.found.colours);
        expect(twin.found.brand, p.found.brand);
        expect(twin.found.material, p.found.material);
        if (p.found.features.isNotEmpty) {
          expect(twin.found.features, isNot(p.found.features), reason: p.name);
        }
      }
    });

    test('ranks every owner\'s item, and files each report again without '
        'it', () async {
      final twins = Lookalike.listFromJson(
        File('test/fixtures/match_twins.json').readAsStringSync(),
      );
      final result = await runMatchEval(
        HashingEmbedder(),
        pairs,
        lookalikes: [...lookalikes, ...twins],
        relative: offlineRelative,
        withoutOwn: true,
      );
      expect(result.poolSize, 41);
      expect(result.notHeld, hasLength(result.total));
      // No report names a kind apart from its owner's item, so every one
      // has a rank, and a top three can't hold more than every report.
      expect(result.top(result.poolSize), result.total);
      expect(result.top(1), lessThanOrEqualTo(result.top(3)));
      for (final row in result.notHeld) {
        expect(row.kept, isFalse);
        expect(row.twinShown, isNotNull, reason: row.pair);
      }
      // Leads from the second pass don't count as the owner's own results.
      expect(result.retained, result.total - result.misses.length);
    });
  });

  group('rankIn', () {
    test('counts only closer items of a kind the search could show', () {
      final pool = [
        _at(0, 10),
        _at(1, 20),
        _at(2, 5),
        MatchCandidate(
          itemId: 3,
          intakeDate: DateTime.utc(2026, 10, 1),
          text: const [1, 0],
          kinds: const {'footwear'},
        ),
      ];
      final query = MatchQuery(text: const [1, 0], kinds: const {'bags'});
      // Item 3 scores highest but is another kind: never shown, no rank.
      expect(rankIn(query, pool, pool[3]), isNull);
      expect(rankIn(query, pool, pool[2]), 1);
      expect(rankIn(query, pool, pool[0]), 2);
      expect(rankIn(query, pool, pool[1]), 3);
      // With no kind named, nothing is apart, and item 3 ranks first.
      final any = MatchQuery(text: const [1, 0]);
      expect(rankIn(any, pool, pool[3]), 1);
      expect(rankIn(any, pool, pool[2]), 2);
    });
  });
}
