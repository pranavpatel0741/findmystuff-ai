import 'dart:convert';

import '../generated/protocol.dart';

/// Where a checked detail sits in an item's record: a distinguishing detail
/// (a mark, an attachment, damage), a piece of writing, or the brand.
const markSource = 'mark';
const writingSource = 'writing';
const brandSource = 'brand';

/// What staff decided about a detail the intake check could not confirm.
const staffConfirmed = 'confirmed';
const staffRemoved = 'removed';

/// A detail the intake check looks at, by its place in the record.
class CheckTarget {
  CheckTarget(
    this.source,
    this.index,
    this.text, {
    this.photo,
    this.damage = false,
    this.writing,
  });

  final String source;
  final int index;
  final String text;

  /// The photo the photo analysis saw it in, counting from 0, if it said.
  final int? photo;

  /// Damage the analysis says it saw: checked blind, since a model told
  /// there is a dent tends to see one.
  final bool damage;

  /// The exact text the analysis says it read, for a piece of writing:
  /// read again blind and compared word for word.
  final String? writing;
}

final _damageWords = RegExp(
  r'dent|scratch|crack|tear|torn|stain|chip|scuff|fray|damage|broken|hole',
  caseSensitive: false,
);

/// What the intake check verifies in [attributes]: every distinguishing
/// detail, every piece of writing and the brand, the details ownership
/// questions are built from.
List<CheckTarget> checkTargets(String? attributes) {
  final json = _decode(attributes);
  final brand = json['brand'];
  return [
    for (final (i, d) in _list(json['distinguishing']).indexed)
      if (d is Map)
        CheckTarget(
          markSource,
          i,
          '${d['feature']}: ${d['detail']}',
          photo: d['frame'] is int ? d['frame'] as int : null,
          damage:
              d['kind'] == 'damage' || _damageWords.hasMatch('${d['feature']}'),
        ),
    for (final (i, t) in _list(json['text_visible']).indexed)
      if (t is Map)
        CheckTarget(
          writingSource,
          i,
          'writing "${t['text']}"'
          '${'${t['where'] ?? ''}'.isEmpty ? '' : ' (${t['where']})'}',
          writing: '${t['text'] ?? ''}',
        ),
    if (brand is Map && '${brand['value'] ?? ''}'.isNotEmpty)
      CheckTarget(
        brandSource,
        0,
        'brand ${brand['value']}'
        '${'${brand['visible_where'] ?? ''}'.isEmpty ? '' : ' (${brand['visible_where']})'}',
      ),
  ];
}

/// Whether [check]'s detail may be asked about: the check confirmed it and
/// staff did not remove it, or staff confirmed it.
bool usableDetail(DetailCheck check) =>
    check.staff == staffConfirmed ||
    (check.staff == null && check.verdict == DetailVerdict.confirmed);

/// Whether [check]'s detail waits for staff to look at the item.
bool needsStaff(DetailCheck check) =>
    check.staff == null && check.verdict != DetailVerdict.confirmed;

/// [attributes] without the details [checks] did not let through, for
/// building ownership questions. Details never checked stay.
String? usableAttributes(String? attributes, List<DetailCheck>? checks) {
  if (attributes == null || checks == null || checks.isEmpty) {
    return attributes;
  }
  final json = _decode(attributes);
  if (json.isEmpty) return attributes;
  Set<int> dropped(String source) => {
    for (final c in checks)
      if (c.source == source && !usableDetail(c)) c.index,
  };
  List<Object?> keep(Object? list, Set<int> drop) => [
    for (final (i, v) in _list(list).indexed)
      if (!drop.contains(i)) v,
  ];
  return jsonEncode({
    for (final e in json.entries)
      if (!(e.key == 'brand' && dropped(brandSource).contains(0)))
        e.key: e.value,
    'distinguishing': keep(json['distinguishing'], dropped(markSource)),
    'text_visible': keep(json['text_visible'], dropped(writingSource)),
  });
}

/// [fresh] verdicts, keeping what staff already decided about the same
/// detail in [previous]: checking again never undoes a person's decision.
List<DetailCheck> mergeStaffDecisions(
  List<DetailCheck> fresh,
  List<DetailCheck>? previous,
) {
  final decided = {
    for (final p in previous ?? const <DetailCheck>[])
      if (p.staff != null) (p.source, p.index, p.detail): p,
  };
  return [
    for (final c in fresh)
      if (decided[(c.source, c.index, c.detail)] case final p?)
        c.copyWith(
          staff: p.staff,
          decidedBy: p.decidedBy,
          decidedAt: p.decidedAt,
        )
      else
        c,
  ];
}

/// The words of [text], lower-cased, without punctuation.
Set<String> words(String text) => {
  for (final w in text.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
    if (w.isNotEmpty) w,
};

/// Whether [claimed] writing is all there, word for word, in what a blind
/// second look [read]. A fragment of a word does not count.
bool sameWriting(String claimed, String? read) {
  final want = words(claimed);
  return want.isNotEmpty && read != null && words(read).containsAll(want);
}

/// [check] in plain words for staff.
String describeCheck(DetailCheck check) => switch (check.staff) {
  staffConfirmed => 'confirmed by staff',
  staffRemoved => 'removed by staff',
  _ => switch (check.verdict) {
    DetailVerdict.confirmed => 'confirmed by the check',
    DetailVerdict.doubtful => 'not confirmed: staff to check',
    DetailVerdict.notVisible => 'not seen in any photo: staff to check',
  },
};

Map<String, dynamic> _decode(String? attributes) {
  if (attributes == null) return const {};
  try {
    final json = jsonDecode(attributes);
    return json is Map<String, dynamic> ? json : const {};
  } on FormatException {
    return const {};
  }
}

List<Object?> _list(Object? v) => v is List ? v : const [];
