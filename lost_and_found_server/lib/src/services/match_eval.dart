import 'dart:convert';

import '../generated/protocol.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'loss_search.dart';
import 'match.dart';

/// The M4 acceptance check, runnable against any [Embedder]: for each pair
/// of (found item, owner's report), corrupt one field at a time across all
/// six field types, as an owner misremembering a detail would, and confirm
/// the owner's item is still in the result set. Any disappearance is an I2
/// violation.
class EvalPair {
  EvalPair(this.name, this.found, this.report, this.wrong);

  final String name;

  /// The found item as intake-vision would describe it.
  final Canonical found;

  /// What the owner says, and a plausible wrong value for each field.
  final Map<LossFieldType, String> report;
  final Map<LossFieldType, String> wrong;

  factory EvalPair.fromJson(Map<String, dynamic> json) {
    final f = json['found'] as Map<String, dynamic>;
    Map<LossFieldType, String> fields(Map<String, dynamic> m) => {
      for (final e in m.entries)
        LossFieldType.fromJson(e.key): e.value as String,
    };
    return EvalPair(
      json['name'] as String,
      Canonical(
        category: [f['category'] as String],
        colours: [f['colour'] as String],
        brand: f['brand'] as String?,
        material: f['material'] as String?,
        features: (f['features'] as List).cast<String>(),
        place: f['place'] as String?,
      ),
      fields(json['report'] as Map<String, dynamic>),
      fields(json['wrong'] as Map<String, dynamic>),
    );
  }

  static List<EvalPair> listFromJson(String source) => [
    for (final p in jsonDecode(source) as List)
      EvalPair.fromJson(p as Map<String, dynamic>),
  ];
}

class EvalResult {
  EvalResult({
    required this.retained,
    required this.total,
    required this.misses,
    required this.lowestTrueRelevance,
    required this.averageResults,
  });

  final int retained;
  final int total;

  /// "pair: field" for every corrupted report that lost its own item.
  final List<String> misses;

  /// The weakest relevance any owner's report had for their own item. The
  /// floor must stay below this, with a margin.
  final double lowestTrueRelevance;

  /// How many items an average report returned, out of all pairs.
  final double averageResults;

  bool get passed => retained == total;
}

Future<EvalResult> runCorruptionEval(
  Embedder embedder,
  List<EvalPair> pairs, {
  double floor = relevanceFloor,
}) async {
  final start = DateTime.utc(2026, 9, 1);
  final candidates = [
    for (final (i, pair) in pairs.indexed)
      MatchCandidate(
        itemId: i,
        intakeDate: start.add(Duration(days: i)),
        text: await embedder.text(canonicalText(pair.found)),
      ),
  ];

  var retained = 0, total = 0, shown = 0;
  var lowest = double.infinity;
  final misses = <String>[];
  for (final (i, pair) in pairs.indexed) {
    for (final field in LossFieldType.values) {
      final fields = [
        for (final e in pair.report.entries)
          LossField(
            field: e.key,
            value: e.key == field ? pair.wrong[field]! : e.value,
            // An honest owner who misremembers usually thinks they are sure.
            sure: true,
          ),
      ];
      final query = await lossQuery(embedder, '', fields, null);
      final ids = match(query, candidates, floor: floor);
      total++;
      shown += ids.length;
      final relevanceToOwn = relevance(query, candidates[i]);
      if (relevanceToOwn < lowest) lowest = relevanceToOwn;
      if (ids.contains(i)) {
        retained++;
      } else {
        misses.add('${pair.name}: ${field.name}');
      }
    }
  }
  return EvalResult(
    retained: retained,
    total: total,
    misses: misses,
    lowestTrueRelevance: lowest,
    averageResults: shown / total,
  );
}
