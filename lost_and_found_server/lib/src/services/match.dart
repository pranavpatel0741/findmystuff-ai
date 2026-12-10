import 'dart:math' as math;

/// Agent 4, match. Pure: vectors in, item ids out.
///
/// Rank, don't filter (I2): the cut-off removes items, and so does one
/// check, the kind. A seeker sure they lost shoes is not shown a wallet
/// that scored over the cut-off on its brown leather; on real embeddings
/// "Brown Shoes" showed two wallets. Kinds go by family ([differentKind]),
/// so an owner who honestly mixes one up (a thermos for a bottle) still
/// sees their item, and a kind they are not sure of, or never named,
/// checks nothing. No other detail (a colour, a brand, a date) is a
/// filter: misremembering one can lower an item's score but cannot
/// silently delete it. And the seeker gets ids in intake-date order with no
/// score: if a seeker could watch an item climb the list as they add a
/// detail, they could read the sealed attributes off the ranking.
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
/// relative/4: relative/3, and an item of the kind the seeker named also
/// shows if it stands out among the items of that kind ([cutoffOf]).
/// relative/3 set the cut-off by every item, so items of another kind could
/// lift it over every item of the right one: on real photos
/// (bin/eval_photo_match.dart), an owner sure of "sneakers" who
/// misremembered the colour saw nothing at all: the cut-off sat just above
/// the closest shoe, and the one item over it, a laptop, was dropped by kind. A cut-off set by the named
/// kind alone fixed that but lost a misremembering owner among near-alike
/// laptops (their scores bunch, so it sits near the top); taking the lower
/// of the two never shows less than relative/3. relative/3: relative/2 and
/// the kind check. relative/2: one standard deviation, floor 0.35.
/// relative/1 (0.5, 0.45) showed short phrases nothing at all, and five or
/// more items for a sentence or for "asdf".
const matchRule = 'relative/4';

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
    this.kinds = const {},
  });

  final int itemId;
  final DateTime intakeDate;
  final List<double> text;
  final List<double>? image;

  /// The item's kind families (see itemKinds), empty when unknown.
  final Set<String> kinds;
}

/// A loss report's vectors. Either may be missing (a photo-only or
/// words-only report), not both.
class MatchQuery {
  MatchQuery({this.text, this.image, this.kinds = const {}})
    : assert(text != null || image != null);

  final List<double>? text;
  final List<double>? image;

  /// The kind families the seeker is sure of (see seekerKinds), empty when
  /// they named none.
  final Set<String> kinds;
}

/// What a search showed, with the scores behind it for the record.
/// Server-internal: the scores never reach the seeker.
class MatchResult {
  MatchResult(
    this.itemIds,
    this.scores,
    this.cutoff, {
    this.droppedByKind = const [],
  });

  /// Shown, newest intake first.
  final List<int> itemIds;

  /// The relevance of each shown item, in [itemIds] order.
  final List<double> scores;

  /// The score an item needed to be shown.
  final double cutoff;

  /// Over the cut-off but of another kind than the seeker named, so not
  /// shown: kept for the record.
  final List<int> droppedByKind;
}

/// Whether [query] and [item] are clearly different kinds of thing: both
/// name a kind, and no family is shared. Unknown on either side is never
/// different.
bool differentKind(MatchQuery query, MatchCandidate item) =>
    query.kinds.isNotEmpty &&
    item.kinds.isNotEmpty &&
    query.kinds.intersection(item.kinds).isEmpty;

/// The [candidates] not of a [differentKind] and at or above [cutoffOf]
/// their scores, newest intake first. [relative], [floor] and
/// [everyItemSetsCutoff] are there for the eval to try other cut-offs.
MatchResult match(
  MatchQuery query,
  List<MatchCandidate> candidates, {
  double relative = relativeCutoff,
  double floor = relevanceFloor,
  bool everyItemSetsCutoff = false,
}) {
  final scored = [for (final c in candidates) (c, relevance(query, c))];
  final cutoff = cutoffOf(
    query,
    scored,
    relative: relative,
    floor: floor,
    everyItemSetsCutoff: everyItemSetsCutoff,
  );
  final over = [
    for (final e in scored)
      if (e.$2 >= cutoff) e,
  ];
  final kept =
      [
        for (final e in over)
          if (!differentKind(query, e.$1)) e,
      ]..sort((a, b) {
        final byDate = b.$1.intakeDate.compareTo(a.$1.intakeDate);
        return byDate != 0 ? byDate : b.$1.itemId.compareTo(a.$1.itemId);
      });
  return MatchResult(
    [for (final (c, _) in kept) c.itemId],
    [for (final (_, s) in kept) s],
    cutoff,
    droppedByKind: [
      for (final (c, _) in over)
        if (differentKind(query, c)) c.itemId,
    ],
  );
}

/// Whether a search with [query] over [pool] would show [item], which must
/// be one of [pool]. Used to alert a seeker about a newly listed item, so
/// the same kind check applies.
bool wouldShow(
  MatchQuery query,
  MatchCandidate item,
  List<MatchCandidate> pool,
) =>
    !differentKind(query, item) &&
    relevance(query, item) >=
        cutoffOf(query, [for (final c in pool) (c, relevance(query, c))]);

/// The score an item must reach to be shown for [query], given every
/// candidate's score: the lower of [cutoffFor] all of them and of the ones
/// the seeker could be shown (not of a [differentKind]). Items of another
/// kind are never shown, so they can no longer crowd out the kind the
/// seeker named: its closest item always shows (above the floor), and
/// nothing relative/3 showed is lost. With no kind named, both are the same.
/// [everyItemSetsCutoff] gives relative/3's cut-off, from every score, so
/// the evals can show what the change did on the same scores.
double cutoffOf(
  MatchQuery query,
  List<(MatchCandidate, double)> scored, {
  double relative = relativeCutoff,
  double floor = relevanceFloor,
  bool everyItemSetsCutoff = false,
}) {
  final all = cutoffFor(
    [for (final (_, s) in scored) s],
    relative: relative,
    floor: floor,
  );
  if (everyItemSetsCutoff) return all;
  return math.min(
    all,
    cutoffFor(
      [
        for (final (c, s) in scored)
          if (!differentKind(query, c)) s,
      ],
      relative: relative,
      floor: floor,
    ),
  );
}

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
