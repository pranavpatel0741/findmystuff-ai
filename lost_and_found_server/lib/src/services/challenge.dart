import 'dart:convert';

import '../generated/protocol.dart';

/// Agent 5, challenge. Not a model: deterministic selection of open-ended
/// questions, each mapped to a sealed feature by its kind.
///
/// Question text comes only from [questionTemplates]; it is never generated
/// from a feature's contents, so a question cannot give away its answer
/// ("Describe any damage", never "Is the left strap torn?").
enum QuestionKind {
  contents,
  marking,
  attachment,
  damage,
  writing,
  brand,
  other,
}

const questionTemplates = <QuestionKind, String>{
  QuestionKind.contents: 'What was inside it?',
  QuestionKind.marking:
      'Describe any stickers, labels or patches on it, and where they are.',
  QuestionKind.attachment:
      'Is anything attached to it, such as a keychain, charm or tag? '
      'Describe it.',
  QuestionKind.damage: 'Describe any damage or wear, and where it is.',
  QuestionKind.writing:
      'Is there any writing, engraving or printing on it? What does it say?',
  QuestionKind.brand: 'Is there a brand name or logo on it? Which one?',
  QuestionKind.other:
      'Describe anything that would set it apart from others like it.',
};

/// Where a sealed detail came from, as staff see it next to each answer.
abstract final class DetailSource {
  static const vision = 'intake-vision';
  static const contentsPhoto = 'finder’s photo of the contents';
  static const finderNote = 'finder’s note';
  static String staff(String email) => 'staff, $email';
}

/// A detail a person wrote down from the item itself.
class AddedDetail {
  const AddedDetail(this.kind, this.detail, this.source);

  final QuestionKind kind;
  final String detail;
  final String source;
}

/// [details] as challenge input, labelled with who added each one. A kind
/// this version doesn't know is left out.
List<AddedDetail> staffAdded(List<StaffDetail> details) => [
  for (final d in details)
    if (QuestionKind.values.asNameMap()[d.kind] case final kind?)
      AddedDetail(kind, d.detail, DetailSource.staff(d.addedByEmail)),
];

/// One thing about an item that only its owner should know, grouped by
/// kind so each question is asked once.
class ChallengeFeature {
  ChallengeFeature(
    this.kind,
    this.details, {
    this.fromFinder = false,
    List<String>? detailSources,
  }) : detailSources =
           detailSources ?? List.filled(details.length, DetailSource.vision);

  final QuestionKind kind;
  final List<String> details;

  /// Where each of [details] came from, in the same order.
  final List<String> detailSources;

  /// From the finder's photo of what was inside: evidence tier 3.
  final bool fromFinder;

  String get key => kind.name;
  String get question => questionTemplates[kind]!;
  String get detail => details.join('; ');

  /// Every source of this feature's details, once each.
  String get source => detailSources.toSet().join(', ');
}

/// The sealed features a challenge can draw on, most memorable first:
/// owners remember what was in their bag and the sticker on it long before
/// a scratch or a brand. From an item's vision [attributes] (JSON, which
/// also holds what the finder's note added), what the finder photographed
/// inside, and details staff [added] from the item itself.
List<ChallengeFeature> challengeFeatures({
  String? attributes,
  List<String>? contentsInside,
  List<AddedDetail> added = const [],
}) {
  final parsed = attributes == null
      ? const <String, dynamic>{}
      : jsonDecode(attributes) as Map<String, dynamic>;

  final byKind = <QuestionKind, List<(String, String)>>{};
  void add(QuestionKind kind, String detail, String source) =>
      (byKind[kind] ??= []).add((detail, source));

  for (final d in (parsed['distinguishing'] as List? ?? const [])) {
    if (d is! Map) continue;
    final feature = '${d['feature'] ?? ''}'.trim();
    final detail = '${d['detail'] ?? ''}'.trim();
    if (detail.isEmpty) continue;
    add(
      // The kind the model chose (intake-vision/5 on); older rows are read
      // from the feature's words.
      QuestionKind.values.asNameMap()[d['kind']] ?? _kindOf(feature),
      feature.isEmpty ? detail : '$feature: $detail',
      DetailSource.vision,
    );
  }
  for (final t in (parsed['text_visible'] as List? ?? const [])) {
    if (t is Map && '${t['text'] ?? ''}'.trim().isNotEmpty) {
      add(
        QuestionKind.writing,
        '"${t['text']}" at ${t['where'] ?? 'unknown'}',
        DetailSource.vision,
      );
    }
  }
  final brand = parsed['brand'];
  if (brand is Map && (brand['confidence'] as num? ?? 0) >= 0.5) {
    add(
      QuestionKind.brand,
      '${brand['value']} (${brand['visible_where']})',
      DetailSource.vision,
    );
  }

  // What the finder's note says that no photo shows. Contents named there
  // are kept apart: a photo of the inside outranks them.
  final noteContents = <String>[];
  for (final d in (parsed['finder_reported'] as List? ?? const [])) {
    if (d is! Map) continue;
    final feature = '${d['feature'] ?? ''}'.trim();
    final detail = '${d['detail'] ?? ''}'.trim();
    if (detail.isEmpty) continue;
    if (feature.toLowerCase().contains('content')) {
      noteContents.add(detail);
    } else {
      add(
        _kindOf(feature),
        feature.isEmpty ? detail : '$feature: $detail',
        DetailSource.finderNote,
      );
    }
  }

  final inside = contentsInside ?? const <String>[];
  final seen = [
    for (final c in (parsed['contents_visible'] as List? ?? const []))
      if (c is String && c.trim().isNotEmpty) c.trim(),
  ];
  // What the finder photographed inside a closed item is the stronger
  // proof (tier 3); what shows from outside, or what the note says, is used
  // only without it.
  if (inside.isNotEmpty) {
    for (final c in inside) {
      add(QuestionKind.contents, c, DetailSource.contentsPhoto);
    }
  } else {
    for (final c in seen) {
      add(QuestionKind.contents, c, DetailSource.vision);
    }
    for (final c in noteContents) {
      add(QuestionKind.contents, c, DetailSource.finderNote);
    }
  }

  for (final d in added) {
    if (d.detail.trim().isNotEmpty) add(d.kind, d.detail.trim(), d.source);
  }

  return [
    for (final kind in QuestionKind.values)
      if (byKind[kind] case final entries?)
        ChallengeFeature(
          kind,
          [for (final (detail, _) in entries) detail],
          detailSources: [for (final (_, source) in entries) source],
          fromFinder: kind == QuestionKind.contents && inside.isNotEmpty,
        ),
  ];
}

QuestionKind _kindOf(String feature) {
  final f = feature.toLowerCase();
  bool has(List<String> words) => words.any(f.contains);
  if (has(['sticker', 'label', 'patch', 'pin', 'decal', 'badge'])) {
    return QuestionKind.marking;
  }
  if (has(['keychain', 'key chain', 'charm', 'tag', 'fob', 'attach', 'ring'])) {
    return QuestionKind.attachment;
  }
  if (has([
    'damage',
    'scratch',
    'crack',
    'dent',
    'tear',
    'fray',
    'stain',
    'wear',
    'repair',
    'chip',
    'peel',
    'hole',
    'scuff',
    'broken',
  ])) {
    return QuestionKind.damage;
  }
  if (has(['engrav', 'text', 'writing', 'print', 'initial', 'monogram'])) {
    return QuestionKind.writing;
  }
  return QuestionKind.other;
}

/// Version of [rankByDistinctiveness], recorded with every claim.
const lookalikeRanking = 'lookalike/1';

/// [features] reordered so that what other listed items of the same kind
/// also have comes last: their sealed [lookalikeAttributes] (JSON) are
/// compared kind by kind, and a feature that many of them share proves
/// little. What the finder photographed inside stays first; ties keep the
/// usual order. No model is asked.
List<ChallengeFeature> rankByDistinctiveness(
  List<ChallengeFeature> features,
  List<String> lookalikeAttributes,
) {
  if (lookalikeAttributes.isEmpty) return features;
  final others = [
    for (final a in lookalikeAttributes) challengeFeatures(attributes: a),
  ];
  int shared(ChallengeFeature f) => others.where((theirs) {
    final same = theirs.where((t) => t.kind == f.kind);
    return same.any(
      (t) => t.details.any((d) => f.details.any((mine) => _similar(mine, d))),
    );
  }).length;

  final counts = {for (final f in features) f.key: shared(f)};
  final order = {for (final (i, f) in features.indexed) f.key: i};
  return [...features]..sort((a, b) {
    if (a.fromFinder != b.fromFinder) return a.fromFinder ? -1 : 1;
    final byCount = counts[a.key]!.compareTo(counts[b.key]!);
    return byCount != 0 ? byCount : order[a.key]!.compareTo(order[b.key]!);
  });
}

const _stopWords = {
  'a', 'an', 'and', 'at', 'by', 'for', 'from', 'in', 'is', 'it', 'its', //
  'near', 'of', 'on', 'or', 'the', 'to', 'with',
};

Set<String> _words(String s) => {
  for (final w in s.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
    if (w.length > 1 && !_stopWords.contains(w)) w,
};

/// Two details say much the same thing: at least half their words match.
bool _similar(String a, String b) {
  final x = _words(a), y = _words(b);
  if (x.isEmpty || y.isEmpty) return false;
  return x.intersection(y).length / x.union(y).length >= 0.5;
}

class ChallengeSelection {
  ChallengeSelection(this.features, this.required);

  final List<ChallengeFeature> features;

  /// Consistent answers needed: 2 of 3, or 2 of 2. Never fewer: the
  /// threshold does not relax because an item has fewer features.
  final int required;

  bool get unverifiable => features.isEmpty;
  List<String> get questions => [for (final f in features) f.question];
  List<String> get keys => [for (final f in features) f.key];

  /// What each question is checked against, and where it came from: saved
  /// with the claim so later changes to the item don't alter it.
  List<String> get details => [for (final f in features) f.detail];
  List<String> get sources => [for (final f in features) f.source];
}

/// The features claim [challenge] asked about, by key: the copy saved when
/// it opened, or, for a claim from before copies were kept, null.
Map<String, ChallengeFeature>? savedFeatures(Challenge challenge) {
  final details = challenge.sealedDetails;
  final sources = challenge.detailSources;
  if (details == null || sources == null) return null;
  return {
    for (final (i, key) in challenge.featureKeys.indexed)
      if (QuestionKind.values.asNameMap()[key] case final kind?)
        if (details.elementAtOrNull(i) case final detail?)
          key: ChallengeFeature(
            kind,
            [detail],
            detailSources: [sources.elementAtOrNull(i) ?? DetailSource.vision],
            fromFinder:
                kind == QuestionKind.contents &&
                (sources.elementAtOrNull(i) ?? '').contains(
                  DetailSource.contentsPhoto,
                ),
          ),
  };
}

/// Picks the questions for a new claim. Three features when there are
/// three or more (2 of 3 to pass); two when there are two (2 of 2); none
/// when there are fewer, and the item is unverifiable by challenge.
///
/// A second claimant on the same item gets a different set where the item
/// has enough features ([previous] holds earlier claims' feature keys), so
/// one person's attempt teaches the next nothing.
ChallengeSelection selectChallenge(
  List<ChallengeFeature> available, {
  List<List<String>> previous = const [],
}) {
  if (available.length < 2) return ChallengeSelection([], 0);
  if (available.length == 2) return ChallengeSelection(available, 2);

  final used = {for (final p in previous) (p.toList()..sort()).join(',')};
  for (var a = 0; a < available.length; a++) {
    for (var b = a + 1; b < available.length; b++) {
      for (var c = b + 1; c < available.length; c++) {
        final pick = [available[a], available[b], available[c]];
        final key = ([for (final f in pick) f.key]..sort()).join(',');
        if (!used.contains(key)) return ChallengeSelection(pick, 2);
      }
    }
  }
  return ChallengeSelection(available.take(3).toList(), 2);
}

/// The pass rule, applied in code after grading: unclear is not consistent,
/// and an answer that contradicts the record fails the challenge however
/// many others agree. Without that, someone whose own item was never handed
/// in passed on its near-identical twin in 5 of 10 claims, each time on the
/// shared brand and one vague answer, and 4 of the 5 had contradicted the
/// record on another question (bin/eval_claims.dart). A real owner who
/// misremembers goes to staff as "could not be verified", not refused.
bool challengePassed(List<GradeResult> results, int required) =>
    required > 0 &&
    !results.contains(GradeResult.inconsistent) &&
    results.where((r) => r == GradeResult.consistent).length >= required;

/// The evidence tier, by rule (docs/DECISIONS.md, D-10). Identity is never
/// a tier.
(int, String) evidenceTier({
  required bool passed,
  required int asked,
  required bool contentsMatched,
  required bool reportPredatesListing,
  bool possessionProof = false,
}) {
  if (possessionProof) {
    return (4, 'Possession proven in person');
  }
  if (contentsMatched) {
    return (3, 'Named what was inside the closed item');
  }
  if (passed) {
    return asked >= 3
        ? (2, 'Passed the challenge, 2 of 3')
        : (2, 'Passed the challenge, 2 of 2 (item has few features)');
  }
  if (reportPredatesListing) {
    return (1, 'Reported lost before the item was listed');
  }
  return (0, 'Nothing beyond what the public view shows');
}
