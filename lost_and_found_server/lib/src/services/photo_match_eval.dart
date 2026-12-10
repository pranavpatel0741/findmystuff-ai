import 'dart:convert';

import '../generated/protocol.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'loss_search.dart';
import 'match.dart';
import 'match_eval.dart' show fixtureCanonical, rankIn;
import 'match_notes.dart' show itemKinds, kindFamilies;
import 'reembed.dart' show searchText;

/// Words, a photo, or both: the three ways a seeker can search, compared on
/// photos taken independently. The desk photographs each item as it would
/// at intake; the owner's photo is their own, taken on another day, in
/// other light, from another angle. Some items have a near-identical twin
/// (another person's item of the same model and colour), and some reports
/// are for items that were never handed in.
///
/// Retrieval (where the owner's item ranks) is counted apart from wrong
/// leads (what is shown when the owner's item isn't there).
enum SearchMode {
  /// Words and details only, as most reports are filed.
  words,

  /// One photo of the item and nothing else.
  photo,

  /// Words and details, plus a photo.
  both;

  String get label => switch (this) {
    words => 'words only',
    photo => 'photo only',
    both => 'words and photo',
  };
}

/// A photo in the manifest, by path (relative to the manifest) and the
/// sha256 of its bytes. The sha256 lets a replay find its recorded vector
/// without the photo, so the photos themselves never need publishing.
class PhotoRef {
  PhotoRef(this.path, this.sha256);

  final String path;

  /// Empty until the first recorded run fills it in.
  final String sha256;
}

/// One item at the desk: the text it is indexed by, its kinds, and the
/// desk's photo of it (the first photo, the one the server embeds).
class PhotoItem {
  PhotoItem(this.id, this.text, this.kinds, this.photo, {this.twinOf});

  /// From a record written like the search fixtures.
  factory PhotoItem.fromFound(
    String id,
    Canonical found,
    PhotoRef photo, {
    String? twinOf,
  }) => PhotoItem(
    id,
    canonicalText(found),
    kindFamilies(found.category),
    photo,
    twinOf: twinOf,
  );

  /// From a record as the app stored it: the desk's category tap, where it
  /// was found, and intake-vision's sealed attributes. Indexed and given
  /// kinds by the server's own functions ([searchText], [itemKinds]).
  factory PhotoItem.fromStored(
    String id, {
    required String tap,
    required String place,
    required String? attributes,
    required PhotoRef photo,
    String? twinOf,
  }) => PhotoItem(
    id,
    searchText((
      itemId: 0,
      category: tap,
      location: place,
      attributes: attributes,
    )),
    itemKinds(tap: tap, attributes: attributes),
    photo,
    twinOf: twinOf,
  );

  final String id;

  /// What the item is indexed by for search.
  final String text;
  final Set<String> kinds;
  final PhotoRef photo;

  /// The item this one is nearly identical to, when it is a twin.
  final String? twinOf;
}

/// One loss report: the owner's words and details, and their own photo.
class PhotoReport {
  PhotoReport(this.id, this.ownerOf, this.words, this.details, this.photo);

  final String id;

  /// The item this person lost, or null when it was never handed in.
  final String? ownerOf;
  final String words;
  final List<LossField> details;
  final PhotoRef photo;
}

class PhotoManifest {
  PhotoManifest(this.items, this.reports) {
    final ids = <String>{};
    for (final i in items) {
      if (!ids.add(i.id)) throw FormatException('Item ${i.id} appears twice');
    }
    for (final i in items) {
      if (i.twinOf case final t? when !ids.contains(t)) {
        throw FormatException('Item ${i.id} is a twin of $t, not an item');
      }
    }
    final reportIds = <String>{};
    for (final r in reports) {
      if (!reportIds.add(r.id)) {
        throw FormatException('Report ${r.id} appears twice');
      }
      if (r.ownerOf case final o? when !ids.contains(o)) {
        throw FormatException('Report ${r.id} is for $o, not an item');
      }
    }
    if (items.isEmpty || reports.isEmpty) {
      throw const FormatException('Needs at least one item and one report');
    }
  }

  factory PhotoManifest.fromJson(Map<String, dynamic> json) {
    PhotoRef photo(Map<String, dynamic> m) =>
        PhotoRef(m['photo'] as String, (m['sha256'] as String?) ?? '');
    return PhotoManifest(
      [
        for (final i in (json['items'] as List).cast<Map<String, dynamic>>())
          if (i.containsKey('found'))
            PhotoItem.fromFound(
              i['id'] as String,
              fixtureCanonical(i['found'] as Map<String, dynamic>),
              photo(i),
              twinOf: i['twin_of'] as String?,
            )
          else
            PhotoItem.fromStored(
              i['id'] as String,
              tap: i['tap'] as String,
              place: i['place'] as String,
              attributes: i['attributes'] as String?,
              photo: photo(i),
              twinOf: i['twin_of'] as String?,
            ),
      ],
      [
        for (final r in json['reports'] as List)
          PhotoReport(
            (r as Map<String, dynamic>)['id'] as String,
            r['owner_of'] as String?,
            (r['words'] as String?) ?? '',
            [
              for (final MapEntry(:key, :value)
                  in ((r['details'] as Map<String, dynamic>?) ?? {}).entries)
                LossField(
                  field: LossFieldType.fromJson(key),
                  value: value as String,
                  sure: !((r['not_sure'] as List?) ?? const []).contains(key),
                ),
            ],
            photo(r),
          ),
      ],
    );
  }

  static PhotoManifest parse(String source) =>
      PhotoManifest.fromJson(jsonDecode(source) as Map<String, dynamic>);

  final List<PhotoItem> items;
  final List<PhotoReport> reports;

  /// The near-identical twin of [itemId], either way round.
  PhotoItem? twinOf(String itemId) {
    for (final i in items) {
      if (i.twinOf == itemId) return i;
    }
    final own = items.firstWhere((i) => i.id == itemId);
    return own.twinOf == null
        ? null
        : items.firstWhere((i) => i.id == own.twinOf);
  }
}

/// Which search a row comes from.
enum PhotoPass {
  /// The owner's item is at the desk.
  held,

  /// The same report again, with the owner's item taken out of the pool.
  ownRemoved,

  /// A report for an item that was never handed in.
  neverHandedIn,
}

class PhotoRow {
  PhotoRow({
    required this.report,
    required this.mode,
    required this.pass,
    required this.shown,
    this.kept,
    this.rank,
    this.twinShown,
    this.twinRank,
  });

  final String report;
  final SearchMode mode;
  final PhotoPass pass;

  /// Items shown.
  final int shown;

  /// For [PhotoPass.held]: whether the owner's item was shown, and where it
  /// ranked (null when the kind check kept it out).
  final bool? kept;
  final int? rank;

  /// When the owner's item has a twin at the desk: whether it was shown,
  /// and where it ranked.
  final bool? twinShown;
  final int? twinRank;

  Map<String, Object?> toJson() => {
    'report': report,
    'mode': mode.name,
    'pass': pass.name,
    'shown': shown,
    if (pass == PhotoPass.held) ...{'kept': kept, 'rank': rank},
    if (twinShown != null) ...{'twin': twinShown, 'twinRank': twinRank},
  };
}

class PhotoEvalResult {
  PhotoEvalResult(this.poolSize, this.rows);

  final int poolSize;
  final List<PhotoRow> rows;

  Iterable<PhotoRow> held(SearchMode m) =>
      rows.where((r) => r.mode == m && r.pass == PhotoPass.held);

  Iterable<PhotoRow> notHeld(SearchMode m) =>
      rows.where((r) => r.mode == m && r.pass != PhotoPass.held);

  int top(SearchMode m, int k) =>
      held(m).where((r) => r.rank != null && r.rank! <= k).length;

  int kept(SearchMode m) => held(m).where((r) => r.kept!).length;

  int notHeldEmpty(SearchMode m) =>
      notHeld(m).where((r) => r.shown == 0).length;

  double notHeldAverageShown(SearchMode m) {
    final n = notHeld(m).toList();
    return n.isEmpty ? 0 : n.fold(0, (s, r) => s + r.shown) / n.length;
  }

  /// Not-held searches where the owner's item has a twin at the desk.
  Iterable<PhotoRow> twinCases(SearchMode m) =>
      notHeld(m).where((r) => r.twinShown != null);

  int twinShown(SearchMode m) => twinCases(m).where((r) => r.twinShown!).length;

  int twinFirst(SearchMode m) =>
      twinCases(m).where((r) => r.twinRank == 1).length;
}

/// The vector for a photo: from its bytes when the photo is here, or from a
/// recording by its sha256 when it isn't.
typedef PhotoVector = Future<List<double>> Function(PhotoRef photo);

/// Every report in [manifest], searched three ways ([SearchMode]) against
/// every item, under the rule the app uses ([match], [relevance]). Each
/// report is searched again without its owner's item, as when it was never
/// handed in; reports for items never handed in are searched once.
/// [everyItemSetsCutoff] searches as relative/3 did, to compare.
Future<PhotoEvalResult> runPhotoMatchEval(
  Embedder embedder,
  PhotoManifest manifest,
  PhotoVector photoVector, {
  bool everyItemSetsCutoff = false,
}) async {
  final start = DateTime.utc(2026, 9, 1);
  final pool = [
    for (final (i, item) in manifest.items.indexed)
      MatchCandidate(
        itemId: i,
        intakeDate: start.add(Duration(days: i)),
        text: await embedder.text(item.text),
        image: await photoVector(item.photo),
        kinds: item.kinds,
      ),
  ];
  int indexOf(String id) => manifest.items.indexWhere((i) => i.id == id);

  Future<MatchQuery> query(PhotoReport r, SearchMode mode) async {
    if (mode == SearchMode.photo) {
      // A photo-only report names no kind, so nothing is kept out by kind.
      return MatchQuery(image: await photoVector(r.photo));
    }
    final q = await lossQuery(embedder, r.words, r.details, null);
    if (mode == SearchMode.words) return q;
    return MatchQuery(
      text: q.text,
      image: await photoVector(r.photo),
      kinds: q.kinds,
    );
  }

  final rows = <PhotoRow>[];
  for (final mode in SearchMode.values) {
    for (final r in manifest.reports) {
      final q = await query(r, mode);
      final owner = r.ownerOf;
      if (owner == null) {
        rows.add(
          PhotoRow(
            report: r.id,
            mode: mode,
            pass: PhotoPass.neverHandedIn,
            shown: match(
              q,
              pool,
              everyItemSetsCutoff: everyItemSetsCutoff,
            ).itemIds.length,
          ),
        );
        continue;
      }
      final own = indexOf(owner);
      final twin = manifest.twinOf(owner);
      final twinCandidate = twin == null ? null : pool[indexOf(twin.id)];
      final shown = match(
        q,
        pool,
        everyItemSetsCutoff: everyItemSetsCutoff,
      ).itemIds;
      rows.add(
        PhotoRow(
          report: r.id,
          mode: mode,
          pass: PhotoPass.held,
          shown: shown.length,
          kept: shown.contains(own),
          rank: rankIn(q, pool, pool[own]),
          twinShown: twinCandidate == null
              ? null
              : shown.contains(twinCandidate.itemId),
          twinRank: twinCandidate == null
              ? null
              : rankIn(q, pool, twinCandidate),
        ),
      );
      final others = [
        for (final c in pool)
          if (c.itemId != own) c,
      ];
      final shownWithout = match(
        q,
        others,
        everyItemSetsCutoff: everyItemSetsCutoff,
      ).itemIds;
      rows.add(
        PhotoRow(
          report: r.id,
          mode: mode,
          pass: PhotoPass.ownRemoved,
          shown: shownWithout.length,
          twinShown: twinCandidate == null
              ? null
              : shownWithout.contains(twinCandidate.itemId),
          twinRank: twinCandidate == null
              ? null
              : rankIn(q, others, twinCandidate),
        ),
      );
    }
  }
  return PhotoEvalResult(pool.length, rows);
}
