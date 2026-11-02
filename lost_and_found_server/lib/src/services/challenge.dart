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

/// One thing about an item that only its owner should know, grouped by
/// kind so each question is asked once.
class ChallengeFeature {
  ChallengeFeature(this.kind, this.details, {this.fromFinder = false});

  final QuestionKind kind;
  final List<String> details;

  /// From the finder's photo of what was inside: evidence tier 3.
  final bool fromFinder;

  String get key => kind.name;
  String get question => questionTemplates[kind]!;
  String get detail => details.join('; ');
}

/// The sealed features a challenge can draw on, from an item's vision
/// [attributes] (JSON) and what the finder photographed inside, most
/// memorable first:
/// owners remember what was in their bag and the sticker on it long before
/// a scratch or a brand.
List<ChallengeFeature> challengeFeatures({
  String? attributes,
  List<String>? contentsInside,
}) {
  final parsed = attributes == null
      ? const <String, dynamic>{}
      : jsonDecode(attributes) as Map<String, dynamic>;

  final byKind = <QuestionKind, List<String>>{};
  void add(QuestionKind kind, String detail) =>
      (byKind[kind] ??= []).add(detail);

  for (final d in (parsed['distinguishing'] as List? ?? const [])) {
    if (d is! Map) continue;
    final feature = '${d['feature'] ?? ''}'.trim();
    final detail = '${d['detail'] ?? ''}'.trim();
    if (detail.isEmpty) continue;
    add(_kindOf(feature), feature.isEmpty ? detail : '$feature: $detail');
  }
  for (final t in (parsed['text_visible'] as List? ?? const [])) {
    if (t is Map && '${t['text'] ?? ''}'.trim().isNotEmpty) {
      add(QuestionKind.writing, '"${t['text']}" at ${t['where'] ?? 'unknown'}');
    }
  }
  final brand = parsed['brand'];
  if (brand is Map && (brand['confidence'] as num? ?? 0) >= 0.5) {
    add(QuestionKind.brand, '${brand['value']} (${brand['visible_where']})');
  }
  final inside = contentsInside ?? const <String>[];
  final seen = [
    for (final c in (parsed['contents_visible'] as List? ?? const []))
      if (c is String && c.trim().isNotEmpty) c.trim(),
  ];
  // What the finder photographed inside a closed item is the stronger
  // proof (tier 3); what shows from outside is used only without it.
  for (final c in inside.isNotEmpty ? inside : seen) {
    add(QuestionKind.contents, c);
  }

  return [
    for (final kind in QuestionKind.values)
      if (byKind[kind] case final details?)
        ChallengeFeature(
          kind,
          details,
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

class ChallengeSelection {
  ChallengeSelection(this.features, this.required);

  final List<ChallengeFeature> features;

  /// Consistent answers needed: 2 of 3, or 2 of 2. Never fewer: the
  /// threshold does not relax because an item has fewer features.
  final int required;

  bool get unverifiable => features.isEmpty;
  List<String> get questions => [for (final f in features) f.question];
  List<String> get keys => [for (final f in features) f.key];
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

/// The pass rule, applied in code after grading: unclear is not consistent.
bool challengePassed(List<GradeResult> results, int required) =>
    required > 0 &&
    results.where((r) => r == GradeResult.consistent).length >= required;

/// The evidence tier, by rule (spec §6). Identity is never a tier.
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
