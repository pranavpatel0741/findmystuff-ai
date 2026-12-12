import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../generated/protocol.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'loss_search.dart';
import 'match.dart';
import 'match_notes.dart' show kindFamilies;

/// The match acceptance check, runnable against any [Embedder]: for each
/// pair of (found item, owner's report), file the reports an owner might
/// (every detail right, one or two misremembered, only their own words, or
/// barely anything) against a pool that also holds lookalikes, and confirm
/// the owner's item is in every one of their results. Any disappearance is
/// an I2 violation.
class EvalPair {
  EvalPair(this.name, this.found, this.report, this.wrong);

  final String name;

  /// The found item as intake-vision would describe it.
  final Canonical found;

  /// What the owner says, and a plausible wrong value for each field.
  final Map<LossFieldType, String> report;
  final Map<LossFieldType, String> wrong;

  factory EvalPair.fromJson(Map<String, dynamic> json) {
    Map<LossFieldType, String> fields(Map<String, dynamic> m) => {
      for (final e in m.entries)
        LossFieldType.fromJson(e.key): e.value as String,
    };
    return EvalPair(
      json['name'] as String,
      fixtureCanonical(json['found'] as Map<String, dynamic>),
      fields(json['report'] as Map<String, dynamic>),
      fields(json['wrong'] as Map<String, dynamic>),
    );
  }

  static List<EvalPair> listFromJson(String source) => [
    for (final p in jsonDecode(source) as List)
      EvalPair.fromJson(p as Map<String, dynamic>),
  ];
}

/// Someone else's listed item, like one of the pairs' in kind but not in
/// its details: what a real owner's item has to beat.
class Lookalike {
  Lookalike(this.imitates, this.found, {this.twin = false});

  /// The [EvalPair.name] it resembles.
  final String imitates;
  final Canonical found;

  /// Almost identical to it: the same kind, colour, brand and material,
  /// told apart only by sealed details such as a sticker or a dent.
  final bool twin;

  static List<Lookalike> listFromJson(String source) => [
    for (final l in jsonDecode(source) as List)
      Lookalike(
        (l as Map<String, dynamic>)['imitates'] as String,
        fixtureCanonical(l['found'] as Map<String, dynamic>),
        twin: l['twin'] == true,
      ),
  ];
}

/// A found item as the fixtures write it: one category and colour.
Canonical fixtureCanonical(Map<String, dynamic> f) => Canonical(
  category: [f['category'] as String],
  colours: [f['colour'] as String],
  brand: f['brand'] as String?,
  material: f['material'] as String?,
  features: (f['features'] as List).cast<String>(),
  place: f['place'] as String?,
);

/// The reports an owner of [p] might file, by set name.
List<(String set, String words, List<LossField> fields)> ownerReports(
  EvalPair p,
) {
  // An honest owner who misremembers usually thinks they are sure.
  List<LossField> fields(
    Map<LossFieldType, String> m, {
    Set<LossFieldType> unsure = const {},
  }) => [
    for (final e in m.entries)
      LossField(field: e.key, value: e.value, sure: !unsure.contains(e.key)),
  ];
  Map<LossFieldType, String> wrong(List<LossFieldType> types) => {
    ...p.report,
    for (final t in types) t: p.wrong[t]!,
  };
  final r = p.report;
  return [
    ('all details right', '', fields(r)),
    for (final t in LossFieldType.values)
      ('one detail wrong', '', fields(wrong([t]))),
    (
      'two wrong: colour and marks',
      '',
      fields(wrong([LossFieldType.colour, LossFieldType.marks])),
    ),
    (
      'two wrong: brand and place',
      '',
      fields(wrong([LossFieldType.brand, LossFieldType.place])),
    ),
    (
      'wrong colour, marked not sure',
      '',
      fields(
        wrong([LossFieldType.colour]),
        unsure: {LossFieldType.colour},
      ),
    ),
    (
      'own words only',
      'I lost my ${r[LossFieldType.colour]} ${r[LossFieldType.brand]} '
          '${r[LossFieldType.category]} at ${r[LossFieldType.place]}. '
          '${r[LossFieldType.marks]}.',
      const <LossField>[],
    ),
    // What many seekers type: the item in a few words, no sentence.
    (
      'short phrase',
      '${r[LossFieldType.colour]} ${r[LossFieldType.brand]} '
          '${r[LossFieldType.category]}, ${r[LossFieldType.marks]}',
      const <LossField>[],
    ),
    (
      'few words',
      '${r[LossFieldType.colour]} ${r[LossFieldType.category]}',
      const <LossField>[],
    ),
    (
      'vague: category and colour',
      '',
      fields({
        LossFieldType.category: r[LossFieldType.category]!,
        LossFieldType.colour: r[LossFieldType.colour]!,
      }),
    ),
  ];
}

/// How one set of reports did.
class SetResult {
  SetResult(this.name);

  final String name;
  int total = 0;

  /// Reports whose owner's item was shown.
  int retained = 0;

  /// Reports whose owner's item scored above every other item.
  int closest = 0;

  int _shown = 0;

  /// Items over the cut-off the kind check kept from these reports.
  int droppedByKind = 0;

  double lowestOwnRelevance = double.infinity;

  /// The fewest standard deviations an owner's item scored above the
  /// average of its search. [relativeCutoff] must stay below this, with a
  /// margin.
  double lowestOwnDeviations = double.infinity;

  /// "pair" for every report that lost its owner's item.
  final misses = <String>[];

  double get averageShown => total == 0 ? 0 : _shown / total;
  bool get passed => retained == total;
}

/// One owner's report and what it showed.
class ReportRow {
  ReportRow({
    required this.pair,
    required this.set,
    required this.kept,
    required this.shown,
    required this.lookalikes,
    this.rank,
    this.held = true,
    this.twinShown,
    this.twinRank,
  });

  final String pair;
  final String set;

  /// Whether the owner's item was shown (I2). Always false when not [held].
  final bool kept;

  /// Items shown in all, the owner's included.
  final int shown;

  /// Of those, lookalikes made to resemble this owner's item.
  final int lookalikes;

  /// Where the owner's item ranked by score among the items of a kind the
  /// search could show (1 is the closest), or null when it couldn't be
  /// shown. The owner sees no ranking; staff and the eval do.
  final int? rank;

  /// False for the second pass, in which the owner's item isn't at the
  /// desk: everything shown is someone else's, a lead staff must turn down.
  final bool held;

  /// When not [held]: whether the owner's item's near-identical twin was
  /// shown, and where it ranked.
  final bool? twinShown;
  final int? twinRank;

  /// Other people's items shown.
  int get others => shown - (kept ? 1 : 0);

  Map<String, Object?> toJson() => held
      ? {
          'pair': pair,
          'set': set,
          'kept': kept,
          'shown': shown,
          'lookalikes': lookalikes,
          'rank': rank,
        }
      : {
          'pair': pair,
          'set': set,
          'held': false,
          'shown': shown,
          'lookalikes': lookalikes,
          'twin': twinShown,
          'twinRank': twinRank,
        };
}

class EvalResult {
  EvalResult(this.poolSize, this.sets, [this.rows = const []]);

  final int poolSize;
  final List<SetResult> sets;

  /// Every report, in the order filed: first with the owner's item at the
  /// desk, then (if run) without it.
  final List<ReportRow> rows;

  Iterable<ReportRow> get _held => rows.where((r) => r.held);

  /// The reports filed when the owner's item isn't at the desk.
  List<ReportRow> get notHeld => [
    for (final r in rows)
      if (!r.held) r,
  ];

  /// Other people's items an average report showed.
  double get averageOthers =>
      _held.fold(0, (n, r) => n + r.others) / math.max(_held.length, 1);

  /// Reports that showed the owner's item and nothing else.
  int get onlyOwn => _held.where((r) => r.kept && r.others == 0).length;

  /// Reports that showed at least one lookalike of the owner's item.
  int get withLookalike => _held.where((r) => r.lookalikes > 0).length;

  /// Reports whose owner's item ranked in the top [k] by score.
  int top(int k) => _held.where((r) => (r.rank ?? k + 1) <= k).length;

  /// Of [notHeld]: reports that showed nothing at all.
  int get notHeldEmpty => notHeld.where((r) => r.shown == 0).length;

  /// Of [notHeld]: reports that showed the owner's item's twin, and that
  /// ranked it first.
  int get notHeldTwinShown => notHeld.where((r) => r.twinShown == true).length;
  int get notHeldTwinFirst => notHeld.where((r) => r.twinRank == 1).length;

  /// Of [notHeld]: someone else's items an average report showed.
  double get notHeldAverageShown =>
      notHeld.fold(0, (n, r) => n + r.shown) / math.max(notHeld.length, 1);

  int get retained => sets.fold(0, (n, s) => n + s.retained);
  int get total => sets.fold(0, (n, s) => n + s.total);
  int get droppedByKind => sets.fold(0, (n, s) => n + s.droppedByKind);

  /// "set: pair" for every report that lost its owner's item.
  List<String> get misses => [
    for (final s in sets)
      for (final m in s.misses) '${s.name}: $m',
  ];

  bool get passed => retained == total;

  /// How many items an average report was shown, out of [poolSize].
  double get averageResults =>
      sets.fold(0.0, (n, s) => n + s._shown) / math.max(total, 1);

  SetResult operator [](String name) => sets.singleWhere((s) => s.name == name);
}

/// Where [item] ranks by score among the [pool] items a search with
/// [query] could show (1 is the closest), or null if it couldn't show it.
int? rankIn(MatchQuery query, List<MatchCandidate> pool, MatchCandidate item) {
  if (differentKind(query, item)) return null;
  final score = relevance(query, item);
  return 1 +
      pool
          .where(
            (c) =>
                c.itemId != item.itemId &&
                !differentKind(query, c) &&
                relevance(query, c) > score,
          )
          .length;
}

/// With [withoutOwn], every report is filed a second time against the pool
/// without the owner's item, as when it was never handed in.
Future<EvalResult> runMatchEval(
  Embedder embedder,
  List<EvalPair> pairs, {
  List<Lookalike> lookalikes = const [],
  double relative = relativeCutoff,
  double floor = relevanceFloor,
  bool withoutOwn = false,
  bool everyItemSetsCutoff = false,
}) async {
  final start = DateTime.utc(2026, 9, 1);
  final found = [
    for (final p in pairs) p.found,
    for (final l in lookalikes) l.found,
  ];
  final pool = [
    for (final (i, c) in found.indexed)
      MatchCandidate(
        itemId: i,
        intakeDate: start.add(Duration(days: i)),
        text: await embedder.text(canonicalText(c)),
        kinds: kindFamilies(c.category),
      ),
  ];

  final imitates = [
    for (final _ in pairs) null,
    for (final l in lookalikes) l.imitates,
  ];
  final twins = [
    for (final _ in pairs) false,
    for (final l in lookalikes) l.twin,
  ];
  final sets = <String, SetResult>{};
  final rows = <ReportRow>[];
  for (final (i, pair) in pairs.indexed) {
    for (final (name, words, fields) in ownerReports(pair)) {
      final set = sets[name] ??= SetResult(name);
      final query = await lossQuery(embedder, words, fields, null);
      final result = match(
        query,
        pool,
        relative: relative,
        floor: floor,
        everyItemSetsCutoff: everyItemSetsCutoff,
      );
      final shown = result.itemIds;
      final scores = [for (final c in pool) relevance(query, c)];
      final own = scores[i];
      final mean = scores.fold(0.0, (s, v) => s + v) / scores.length;
      final sd = math.sqrt(
        scores.fold(0.0, (s, v) => s + (v - mean) * (v - mean)) / scores.length,
      );
      set
        ..total += 1
        .._shown += shown.length
        ..droppedByKind += result.droppedByKind.length
        ..lowestOwnRelevance = math.min(set.lowestOwnRelevance, own)
        ..lowestOwnDeviations = math.min(
          set.lowestOwnDeviations,
          sd == 0 ? 0 : (own - mean) / sd,
        );
      if (shown.contains(i)) {
        set.retained++;
      } else {
        set.misses.add(pair.name);
      }
      rows.add(
        ReportRow(
          pair: pair.name,
          set: name,
          kept: shown.contains(i),
          shown: shown.length,
          lookalikes: shown.where((id) => imitates[id] == pair.name).length,
          rank: rankIn(query, pool, pool[i]),
        ),
      );
      if (scores.indexed.every((e) => e.$1 == i || e.$2 < own)) set.closest++;
    }
  }
  if (withoutOwn) {
    for (final (i, pair) in pairs.indexed) {
      final others = [
        for (final c in pool)
          if (c.itemId != i) c,
      ];
      final twin = [
        for (final c in others)
          if (twins[c.itemId] && imitates[c.itemId] == pair.name) c,
      ].firstOrNull;
      for (final (name, words, fields) in ownerReports(pair)) {
        final query = await lossQuery(embedder, words, fields, null);
        final shown = match(
          query,
          others,
          relative: relative,
          floor: floor,
          everyItemSetsCutoff: everyItemSetsCutoff,
        ).itemIds;
        rows.add(
          ReportRow(
            pair: pair.name,
            set: name,
            kept: false,
            shown: shown.length,
            lookalikes: shown.where((id) => imitates[id] == pair.name).length,
            held: false,
            twinShown: twin == null ? null : shown.contains(twin.itemId),
            twinRank: twin == null ? null : rankIn(query, others, twin),
          ),
        );
      }
    }
  }
  return EvalResult(pool.length, sets.values.toList(), rows);
}

/// Embeds each text once, so trying several cut-offs costs nothing more.
class CachingEmbedder implements Embedder {
  CachingEmbedder(this._inner);

  final Embedder _inner;
  final _texts = <String, List<double>>{};

  /// Texts actually sent to [_inner].
  int calls = 0;

  @override
  String get model => _inner.model;

  @override
  int get dimensions => _inner.dimensions;

  @override
  Future<List<double>> text(String text, {bool query = false}) async =>
      _texts['$query\n$text'] ??= await () {
        calls++;
        return _inner.text(text, query: query);
      }();

  @override
  Future<List<double>> image(Uint8List photo) => _inner.image(photo);
}
