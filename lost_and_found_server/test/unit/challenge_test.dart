import 'dart:convert';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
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
    if (brand != null) 'brand': brand,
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
      expect(challengePassed([_c, _c, _i], 2), isTrue);
      expect(challengePassed([_c, _u, _i], 2), isFalse);
      expect(challengePassed([_c, _u, _u], 2), isFalse);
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
