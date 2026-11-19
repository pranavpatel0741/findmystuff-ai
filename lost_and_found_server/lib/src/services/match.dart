import 'dart:math' as math;

/// Agent 4, match. Pure: vectors in, item ids out.
///
/// Rank, never filter (I2): the cut-off is the only thing that removes an
/// item. Nothing a seeker says (a category, a colour, a date) is a filter,
/// so misremembering a detail can lower an item's score but cannot silently
/// delete it. And the seeker gets ids in intake-date order with no score:
/// if a seeker could watch an item climb the list as they add a detail,
/// they could read the sealed attributes off the ranking.
///
/// The cut-off is set by each search's own scores (see [cutoffFor]). Real
/// embeddings put scores on a different scale for each way of writing: on
/// gemini-embedding-2 a sentence scored unrelated items 0.57 to 0.80, while
/// a short phrase ("Black Compaq laptop") scored its owner's item 0.43 and
/// everything else lower. No fixed score works for both, so it is the gap to
/// the rest of the search that counts. Change any of these constants only
/// with bin/eval_match.dart run against real embeddings: every owner's item
/// must stay in their results.
///
/// relative/2: one standard deviation, floor 0.35. relative/1 (0.5, 0.45)
/// showed short phrases nothing at all, and five or more items for a
/// sentence or for "asdf".
const matchRule = 'relative/2';

/// Never shown below this, whatever the other scores. Below the lowest
/// owner's score seen for a short phrase (0.42), so it rarely decides.
const relevanceFloor = 0.35;

/// How many standard deviations above the average score of a search an item
/// must be to be shown. Every owner's item in the eval stood at least 1.7
/// above it.
const relativeCutoff = 1.0;

/// With fewer listed items than this the average says little, and showing
/// them all costs the seeker nothing: only [relevanceFloor] applies.
const relativeFrom = 5;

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

/// What a search showed, with the scores behind it for the record.
/// Server-internal: the scores never reach the seeker.
class MatchResult {
  MatchResult(this.itemIds, this.scores, this.cutoff);

  /// Shown, newest intake first.
  final List<int> itemIds;

  /// The relevance of each shown item, in [itemIds] order.
  final List<double> scores;

  /// The score an item needed to be shown.
  final double cutoff;
}

/// The [candidates] at or above [cutoffFor] their scores, newest intake
/// first. [relative] and [floor] are there for the eval to try other
/// cut-offs.
MatchResult match(
  MatchQuery query,
  List<MatchCandidate> candidates, {
  double relative = relativeCutoff,
  double floor = relevanceFloor,
}) {
  final scored = [for (final c in candidates) (c, relevance(query, c))];
  final cutoff = cutoffFor(
    [for (final (_, s) in scored) s],
    relative: relative,
    floor: floor,
  );
  final kept =
      [
        for (final e in scored)
          if (e.$2 >= cutoff) e,
      ]..sort((a, b) {
        final byDate = b.$1.intakeDate.compareTo(a.$1.intakeDate);
        return byDate != 0 ? byDate : b.$1.itemId.compareTo(a.$1.itemId);
      });
  return MatchResult(
    [for (final (c, _) in kept) c.itemId],
    [for (final (_, s) in kept) s],
    cutoff,
  );
}

/// Whether a search with [query] over [pool] would show [item], which must
/// be one of [pool]. Used to alert a seeker about a newly listed item.
bool wouldShow(
  MatchQuery query,
  MatchCandidate item,
  List<MatchCandidate> pool,
) =>
    relevance(query, item) >=
    cutoffFor([for (final c in pool) relevance(query, c)]);

/// The score an item needs among [scores] to be shown: [relative] standard
/// deviations above their mean, never below [floor] and never above the
/// best score, so the closest items always show. Below [relativeFrom]
/// scores, only the floor.
double cutoffFor(
  List<double> scores, {
  double relative = relativeCutoff,
  double floor = relevanceFloor,
}) {
  if (scores.length < relativeFrom) return floor;
  final mean = scores.fold(0.0, (s, v) => s + v) / scores.length;
  final variance =
      scores.fold(0.0, (s, v) => s + (v - mean) * (v - mean)) / scores.length;
  final best = scores.reduce(math.max);
  return math.max(
    floor,
    math.min(mean + relative * math.sqrt(variance), best),
  );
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
