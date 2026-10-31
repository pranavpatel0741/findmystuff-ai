import 'dart:math' as math;

/// Agent 4, match. Pure: vectors in, item ids out.
///
/// Rank, never filter (I2): the relevance floor is the only thing that
/// removes an item. Nothing a seeker says (a category, a colour, a date) is
/// a filter, so misremembering a detail can lower an item's score but cannot
/// silently delete it. And the output is ids in intake-date order with no
/// score: if a seeker could watch an item climb the list as they add a
/// detail, they could read the sealed attributes off the ranking.
///
/// Raising [relevanceFloor] is filtering by another name. Change it only
/// with the M4 72-of-72 check (bin/eval_match.dart) run against real
/// embeddings.
const relevanceFloor = 0.45;

/// How text and image similarity combine when both sides have a photo.
const textWeight = 0.7;
const imageWeight = 0.3;

/// How much a detail the seeker marked "not sure" counts, relative to one
/// they are sure of.
const unsureWeight = 0.4;

class MatchCandidate {
  MatchCandidate({
    required this.itemId,
    required this.intakeDate,
    required this.text,
    this.image,
  });

  final int itemId;
  final DateTime intakeDate;
  final List<double> text;
  final List<double>? image;
}

/// A loss report's vectors. Either may be missing (a photo-only or
/// words-only report), not both.
class MatchQuery {
  MatchQuery({this.text, this.image}) : assert(text != null || image != null);

  final List<double>? text;
  final List<double>? image;
}

/// The ids of [candidates] at or above [floor], newest intake first.
List<int> match(
  MatchQuery query,
  List<MatchCandidate> candidates, {
  double floor = relevanceFloor,
}) {
  final kept =
      [
        for (final c in candidates)
          if (relevance(query, c) >= floor) c,
      ]..sort((a, b) {
        final byDate = b.intakeDate.compareTo(a.intakeDate);
        return byDate != 0 ? byDate : b.itemId.compareTo(a.itemId);
      });
  return [for (final c in kept) c.itemId];
}

/// Fused similarity of [query] and [candidate]. Server-internal: never
/// returned to anyone.
double relevance(MatchQuery query, MatchCandidate candidate) {
  final qt = query.text, qi = query.image, ci = candidate.image;
  final image = qi != null && ci != null ? cosine(qi, ci) : null;
  if (qt == null) return image ?? 0;
  final text = cosine(qt, candidate.text);
  if (image == null) return text;
  return textWeight * text + imageWeight * image;
}

/// Cosine similarity. Vectors of different lengths come from different
/// models; scoring them 0 would silently hide an item, so it raises.
double cosine(List<double> a, List<double> b) {
  if (a.length != b.length) {
    throw StateError(
      'Embedding dimension mismatch: ${a.length} vs ${b.length}',
    );
  }
  var dot = 0.0, na = 0.0, nb = 0.0;
  for (var i = 0; i < a.length; i++) {
    dot += a[i] * b[i];
    na += a[i] * a[i];
    nb += b[i] * b[i];
  }
  if (na == 0 || nb == 0) return 0;
  return dot / (math.sqrt(na) * math.sqrt(nb));
}

/// The weighted sum of unit-length [parts], normalised. Used to build one
/// query vector from the seeker's own words, the details they are sure of,
/// and (at [unsureWeight]) the ones they are not.
List<double> combine(List<(List<double>, double)> parts) {
  if (parts.isEmpty) throw ArgumentError('Nothing to combine');
  final size = parts.first.$1.length;
  final sum = List<double>.filled(size, 0);
  for (final (vector, weight) in parts) {
    if (vector.length != size) {
      throw StateError(
        'Embedding dimension mismatch: $size vs ${vector.length}',
      );
    }
    final norm = math.sqrt(vector.fold(0.0, (s, v) => s + v * v));
    if (norm == 0) continue;
    for (var i = 0; i < size; i++) {
      sum[i] += weight * vector[i] / norm;
    }
  }
  final norm = math.sqrt(sum.fold(0.0, (s, v) => s + v * v));
  return norm == 0 ? sum : [for (final v in sum) v / norm];
}
