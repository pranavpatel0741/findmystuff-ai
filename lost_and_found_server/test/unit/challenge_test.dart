import 'dart:convert';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:serverpod/serverpod.dart' show UuidValue;
import 'package:test/test.dart';

ItemSealed _sealed({
  List<Map<String, dynamic>> distinguishing = const [],
  List<Map<String, dynamic>> text = const [],
  Map<String, dynamic>? brand,
  List<String>? inside,
}) => ItemSealed(
  itemId: 1,
  attributes: jsonEncode({
    'distinguishing': distinguishing,
    'text_visible': text,
    'brand': ?brand,
  }),
  contentsInside: inside,
);

Map<String, dynamic> _f(String feature, String detail) => {
  'feature': feature,
  'detail': detail,
  'confidence': 0.9,
};

List<ChallengeFeature> _features(ItemSealed s) => challengeFeatures(
  attributes: s.attributes,
  contentsInside: s.contentsInside,
);

const _c = GradeResult.consistent,
    _i = GradeResult.inconsistent,
    _u = GradeResult.unclear;

void main() {
  final rich = _sealed(
    distinguishing: [
      _f('damage', 'left strap frayed near the buckle'),
      _f('sticker', 'faded concert sticker, lower back panel'),
      _f('keychain', 'brass bottle opener on the main zip'),
      _f('damage', 'ink stain inside the front pocket'),
    ],
    text: [
      {'text': 'NF', 'where': 'zip pull'},
    ],
    brand: {
      'value': 'The North Face',
      'confidence': 0.8,
      'visible_where': 'strap',
    },
    inside: ['black phone charger', 'a student ID card'],
  );

  group('features', () {
    test('the finder\'s contents photo outranks what shows outside', () {
      ChallengeFeature contents(List<String>? inside) => challengeFeatures(
        attributes: jsonEncode({
          'contents_visible': ['umbrella poking out of the top'],
        }),
        contentsInside: inside,
      ).singleWhere((f) => f.kind == QuestionKind.contents);

      final photographed = contents(['black phone charger']);
      expect(photographed.details, ['black phone charger']);
      expect(photographed.fromFinder, isTrue);

      final seen = contents(null);
      expect(seen.details, ['umbrella poking out of the top']);
      expect(seen.fromFinder, isFalse, reason: 'not tier 3');
    });

    test('are grouped by kind, most memorable first', () {
      final features = _features(rich);
      expect(
        [for (final f in features) f.kind],
        [
          QuestionKind.contents,
          QuestionKind.marking,
          QuestionKind.attachment,
          QuestionKind.damage,
          QuestionKind.writing,
          QuestionKind.brand,
        ],
      );
      final damage = features.firstWhere((f) => f.kind == QuestionKind.damage);
      expect(damage.details, hasLength(2));
      expect(features.first.fromFinder, isTrue);
    });

    test('a brand the model was unsure of is not used', () {
      final unsure = _sealed(
        brand: {'value': 'Nike', 'confidence': 0.3, 'visible_where': 'side'},
      );
      expect(_features(unsure), isEmpty);
    });
  });

  group('lookalike questions', () {
    String lookalike(List<Map<String, dynamic>> distinguishing) =>
        jsonEncode({'distinguishing': distinguishing});
    List<QuestionKind> kinds(List<ChallengeFeature> f) => [
      for (final x in f) x.kind,
    ];
    final mine = challengeFeatures(attributes: rich.attributes);

    test('a detail other listed items share is asked last', () {
      final ranked = rankByDistinctiveness(mine, [
        lookalike([
          _f('sticker', 'faded concert sticker on the lower back panel'),
        ]),
        lookalike([_f('sticker', 'faded concert sticker, lower back')]),
      ]);
      expect(kinds(ranked).last, QuestionKind.marking);
      expect(
        kinds(selectChallenge(ranked).features),
        isNot(contains(QuestionKind.marking)),
        reason: 'four kinds to choose from: the shared one is left out',
      );
    });

    test('different details of the same kind are not shared', () {
      final ranked = rankByDistinctiveness(mine, [
        lookalike([_f('sticker', 'small rainbow flag sticker on the lid')]),
      ]);
      expect(kinds(ranked), kinds(mine));
    });

    test("the finder's photo of the contents stays first", () {
      final withInside = challengeFeatures(
        attributes: rich.attributes,
        contentsInside: ['black phone charger'],
      );
      final ranked = rankByDistinctiveness(withInside, [
        jsonEncode({
          'distinguishing': [],
          'contents_visible': ['black phone charger'],
        }),
      ]);
      expect(ranked.first.kind, QuestionKind.contents);
      expect(ranked.first.fromFinder, isTrue);
    });

    test('nothing listed alike: the usual order', () {
      expect(rankByDistinctiveness(mine, const []), same(mine));
    });

    test("the model's own kind wins over the feature's words", () {
      final features = challengeFeatures(
        attributes: jsonEncode({
          'distinguishing': [
            {
              'kind': 'damage',
              'feature': 'cutout corner',
              'detail': 'top right corner bent over',
              'visibility': 'clear',
            },
          ],
        }),
      );
      expect(features.single.kind, QuestionKind.damage);
    });
  });

  group('sources beyond the photos', () {
    String notes(List<Map<String, dynamic>> reported, {List<String>? inside}) =>
        jsonEncode({
          'distinguishing': [_f('sticker', 'red sticker on the front pocket')],
          'contents_visible': ['a water bottle'],
          'finder_reported': reported,
        });

    test("the finder's note adds details, labelled as its own", () {
      final features = challengeFeatures(
        attributes: notes([
          {'feature': 'damage', 'detail': 'small tear inside the main pocket'},
        ]),
      );
      final damage = features.singleWhere(
        (f) => f.kind == QuestionKind.damage,
      );
      expect(damage.detail, contains('small tear inside the main pocket'));
      expect(damage.source, DetailSource.finderNote);
      final marking = features.singleWhere(
        (f) => f.kind == QuestionKind.marking,
      );
      expect(marking.source, DetailSource.vision);
    });

    test("note contents count only without a photo of the inside", () {
      final reported = [
        {'feature': 'contents', 'detail': 'a bus pass in the front pocket'},
      ];
      final without = challengeFeatures(attributes: notes(reported));
      final contents = without.singleWhere(
        (f) => f.kind == QuestionKind.contents,
      );
      expect(contents.details, [
        'a water bottle',
        'a bus pass in the front pocket',
      ]);
      expect(
        contents.source,
        '${DetailSource.vision}, ${DetailSource.finderNote}',
      );
      expect(contents.fromFinder, isFalse, reason: 'tier 3 is photo-only');

      final withPhoto = challengeFeatures(
        attributes: notes(reported),
        contentsInside: ['black phone charger'],
      );
      final inside = withPhoto.singleWhere(
        (f) => f.kind == QuestionKind.contents,
      );
      expect(inside.details, ['black phone charger']);
      expect(inside.fromFinder, isTrue);
      expect(inside.source, DetailSource.contentsPhoto);
    });

    test('details staff added count, under their name', () {
      final added = staffAdded([
        StaffDetail(
          itemId: 1,
          kind: 'damage',
          detail: 'scratch across the bottom',
          addedBy: UuidValue.fromString('99999999-9999-4999-8999-999999999999'),
          addedByEmail: 'demo@findmystuff.test',
          addedAt: DateTime.utc(2026, 11, 2),
        ),
        StaffDetail(
          itemId: 1,
          kind: 'no-such-kind',
          detail: 'ignored',
          addedBy: UuidValue.fromString('99999999-9999-4999-8999-999999999999'),
          addedByEmail: 'demo@findmystuff.test',
          addedAt: DateTime.utc(2026, 11, 2),
        ),
      ]);
      expect(added, hasLength(1));
      final damage = challengeFeatures(
        attributes: notes([]),
        added: added,
      ).singleWhere((f) => f.kind == QuestionKind.damage);
      expect(damage.detail, 'scratch across the bottom');
      expect(damage.source, 'staff, demo@findmystuff.test');
    });

    test('a plain item becomes askable once staff add details', () {
      final plain = jsonEncode({'distinguishing': []});
      expect(
        selectChallenge(challengeFeatures(attributes: plain)).unverifiable,
        isTrue,
      );
      final added = [
        const AddedDetail(QuestionKind.damage, 'dent near the cap', 'staff, a'),
        const AddedDetail(
          QuestionKind.writing,
          '"K.L." on the base',
          'staff, a',
        ),
      ];
      final selection = selectChallenge(
        challengeFeatures(attributes: plain, added: added),
      );
      expect(selection.unverifiable, isFalse);
      expect(selection.required, 2);
    });

    test('a claim keeps the details it was asked about', () {
      final selection = selectChallenge(
        challengeFeatures(
          attributes: rich.attributes,
          contentsInside: ['charger'],
        ),
      );
      final challenge = Challenge(
        claimId: 1,
        featureKeys: selection.keys,
        questions: selection.questions,
        sealedDetails: selection.details,
        detailSources: selection.sources,
        required: selection.required,
        unverifiable: selection.unverifiable,
      );
      final saved = savedFeatures(challenge)!;
      expect(saved.keys, selection.keys);
      for (final f in selection.features) {
        expect(saved[f.key]!.detail, f.detail);
        expect(saved[f.key]!.fromFinder, f.fromFinder);
      }
      // A claim from before copies were kept has none.
      expect(savedFeatures(challenge.copyWith(sealedDetails: null)), isNull);
    });
  });

  group('questions', () {
    test('come only from the fixed set and never carry the answer', () {
      final selection = selectChallenge(_features(rich));
      for (final q in selection.questions) {
        expect(questionTemplates.values, contains(q));
        for (final secret in ['concert', 'frayed', 'charger', 'brass', 'NF']) {
          expect(q, isNot(contains(secret)));
        }
      }
    });

    test('three or more features: ask 3, need 2', () {
      final s = selectChallenge(_features(rich));
      expect(s.questions, hasLength(3));
      expect(s.required, 2);
      expect(s.keys, ['contents', 'marking', 'attachment']);
    });

    test('two features: ask 2, still need 2', () {
      final s = selectChallenge(
        _features(
          _sealed(
            distinguishing: [_f('sticker', 'on the lid'), _f('dent', 'corner')],
          ),
        ),
      );
      expect((s.questions.length, s.required), (2, 2));
    });

    test('one feature or none: unverifiable by challenge', () {
      expect(
        selectChallenge(
          _features(_sealed(distinguishing: [_f('sticker', 'lid')])),
        ).unverifiable,
        isTrue,
      );
      expect(
        selectChallenge(_features(_sealed())).unverifiable,
        isTrue,
      );
    });

    test('a second claimant gets a different selection', () {
      final features = _features(rich);
      final first = selectChallenge(features);
      final second = selectChallenge(features, previous: [first.keys]);
      final third = selectChallenge(
        features,
        previous: [first.keys, second.keys],
      );
      expect(second.keys.toSet(), isNot(first.keys.toSet()));
      expect(third.keys.toSet(), isNot(second.keys.toSet()));
      expect(third.keys.toSet(), isNot(first.keys.toSet()));
    });
  });

  group('pass rule, applied in code', () {
    test('2 of 3 passes; unclear never counts', () {
      expect(challengePassed([_c, _c, _u], 2), isTrue);
      expect(challengePassed([_c, _c, _c], 2), isTrue);
      expect(challengePassed([_c, _u, _u], 2), isFalse);
    });

    test('an answer that contradicts the record fails the challenge', () {
      // The twin claims: the shared brand and one vague answer agreed, and
      // another answer contradicted the record.
      expect(challengePassed([_c, _c, _i], 2), isFalse);
      expect(challengePassed([_i, _c, _c], 2), isFalse);
      expect(challengePassed([_c, _u, _i], 2), isFalse);
    });

    test('2 of 2 when there are only two; nothing passes with none', () {
      expect(challengePassed([_c, _c], 2), isTrue);
      expect(challengePassed([_c, _i], 2), isFalse);
      expect(challengePassed([], 0), isFalse);
    });
  });

  group('evidence tier, by rule', () {
    (int, String) tier({
      bool passed = false,
      int asked = 3,
      bool contents = false,
      bool early = false,
      bool possession = false,
    }) => evidenceTier(
      passed: passed,
      asked: asked,
      contentsMatched: contents,
      reportPredatesListing: early,
      possessionProof: possession,
    );

    test('from 4 down to 0', () {
      expect(tier(possession: true).$1, 4);
      expect(tier(contents: true).$1, 3);
      expect(tier(passed: true).$1, 2);
      expect(tier(passed: true, asked: 2).$2, contains('2 of 2'));
      expect(tier(early: true).$1, 1);
      expect(tier().$1, 0);
    });
  });
}
