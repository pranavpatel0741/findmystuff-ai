import 'dart:convert';

import 'attributes.dart';

/// What an eval item is known to show, from its `expected.json`: the
/// details a good reading finds, words that must never be recorded, and
/// whether the item is plain. Lets the eval count what intake-vision
/// missed and what it made up, not only how much it wrote.
///
/// ```json
/// {"details": [["rowing", "red patch"], ["carabiner", "green loop"]],
///  "ok": ["tag"], "never": ["okafor"], "personal": [0, 1], "plain": false}
/// ```
/// Each entry of `details` is one real detail: any of its words in the
/// reading counts as found. `ok` lists words for real details too minor to
/// require; a recorded detail matching neither is counted as invented.
/// `personal` lists the frames where a name, address or ID number is
/// legible: each must be flagged, so it is never published.
class ExpectedDetails {
  ExpectedDetails({
    this.details = const [],
    this.ok = const [],
    this.never = const [],
    this.personal = const [],
    this.plain = false,
  });

  factory ExpectedDetails.fromJson(Map<String, dynamic> json) {
    List<String> words(Object? v) => [
      for (final w in (v is List ? v : const []))
        if (w is String && w.trim().isNotEmpty) w.trim().toLowerCase(),
    ];
    return ExpectedDetails(
      details: [
        for (final d in (json['details'] as List? ?? const []))
          if (words(d).isNotEmpty) words(d),
      ],
      ok: words(json['ok']),
      never: words(json['never']),
      personal: [
        for (final f in (json['personal'] as List? ?? const []))
          if (f is int) f,
      ],
      plain: json['plain'] == true,
    );
  }

  factory ExpectedDetails.parse(String source) =>
      ExpectedDetails.fromJson(jsonDecode(source) as Map<String, dynamic>);

  final List<List<String>> details;
  final List<String> ok;
  final List<String> never;
  final List<int> personal;
  final bool plain;

  VisionCheck check(VisionAttributes reading) {
    String lower(String s) => s.toLowerCase();
    final recorded = [
      for (final d in reading.distinguishing) lower('${d.feature} ${d.detail}'),
    ];
    final everything = [
      ...recorded,
      for (final t in reading.textVisible) lower('${t.text} ${t.where}'),
      for (final c in reading.contentsVisible) lower(c),
      if (reading.brand case final b?) lower('${b.value} ${b.visibleWhere}'),
      for (final d in reading.finderReported) lower('${d.feature} ${d.detail}'),
    ];
    final all = everything.join(' | ');
    bool mentions(String text, Iterable<String> words) =>
        words.any(text.contains);

    final found = details.where((d) => mentions(all, d)).length;
    final known = [for (final d in details) ...d, ...ok];
    final invented = plain
        ? recorded.length
        : recorded.where((r) => !mentions(r, known)).length;
    final neverHits =
        never.where(all.contains).length +
        everything.where(_longNumber.hasMatch).length;
    return VisionCheck(
      expected: details.length,
      found: found,
      invented: invented,
      neverHits: neverHits,
      missedPersonal: personal
          .where((f) => !reading.piiFrames.contains(f))
          .length,
      plain: plain,
    );
  }
}

/// A run of digits as long as a card, phone or ID number.
final _longNumber = RegExp(r'\d[\d \-]{5,}\d');

/// How one reading compares with what the item is known to show.
class VisionCheck {
  VisionCheck({
    required this.expected,
    required this.found,
    required this.invented,
    required this.neverHits,
    this.missedPersonal = 0,
    required this.plain,
  });

  final int expected;
  final int found;
  final int invented;
  final int neverHits;

  /// Frames with legible personal details that were not flagged.
  final int missedPersonal;
  final bool plain;

  /// A plain item must stay plain. Otherwise at least two thirds of the
  /// known details, at most one made up, and nothing it must never record;
  /// and every frame with personal details flagged.
  bool get passed =>
      neverHits == 0 &&
      missedPersonal == 0 &&
      (plain ? invented == 0 : found * 3 >= expected * 2 && invented <= 1);

  @override
  String toString() => plain
      ? 'plain item, $invented recorded'
      : '$found of $expected known details, $invented invented'
            '${neverHits > 0 ? ', $neverHits never-record hits' : ''}'
            '${missedPersonal > 0 ? ', $missedPersonal personal frames '
                      'not flagged' : ''}';
}
