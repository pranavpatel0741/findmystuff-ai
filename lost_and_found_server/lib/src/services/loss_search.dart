import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'agents/gemini_client.dart';
import 'match.dart';
import 'match_notes.dart' show seekerKinds;
import 'notices.dart';
import 'reembed.dart';

/// The seeker's side of search: file a loss report, turn it into a query,
/// match it against listed found items, and record what was shown.
///
/// Seekers only ever get [ItemSummary]s back, in intake-date order. Every
/// run is recorded, including the ones that find nothing (I6).
class LossSearch {
  LossSearch(this._embedder);

  /// Runs [run] with a search on the configured Gemini embedding model. A
  /// Gemini outage is a clear "not available" for the seeker, not a 500.
  static Future<T> withGemini<T>(
    Session session,
    Future<T> Function(LossSearch search) run,
  ) async {
    final key = geminiKeyFrom(session.passwords);
    if (key == null) {
      throw LossReportRejected(reason: 'Search is not available right now.');
    }
    final gemini = GeminiClient(apiKey: key);
    try {
      final model = GeminiModels.from(session.passwords).embedding;
      return await unavailableWhenDown(
        session,
        () => run(LossSearch(GeminiEmbedder(gemini, model: model))),
      );
    } finally {
      gemini.close();
    }
  }

  /// Runs [run], turning a Gemini failure into "not available": an error
  /// the seeker sees, never an empty result that reads as "nothing found".
  /// Nothing is saved on the way, because a report is embedded before it
  /// is stored, so the day's report count is not used up either.
  static Future<T> unavailableWhenDown<T>(
    Session session,
    Future<T> Function() run,
  ) async {
    try {
      return await run();
    } on GeminiException catch (e) {
      session.log('Search unavailable: $e', level: LogLevel.warning);
      throw LossReportRejected(
        reason: 'Search isn’t available right now. Try again in a while.',
      );
    }
  }

  static const maxTextLength = 2000;
  static const maxFieldLength = 200;
  static const maxFields = 20;

  /// New reports per person per day. Searching again is not limited. The
  /// cap keeps the relevance floor from being used to probe a listed
  /// item's sealed detail one report at a time.
  static const maxReportsPerDay = 5;

  final Embedder _embedder;

  Future<LossReportResult> file(
    Session session, {
    required String text,
    required List<LossField> fields,
    Uint8List? photo,
    DateTime? lostAt,
  }) async {
    final words = text.trim();
    final details = [
      for (final f in fields)
        if (f.value.trim().isNotEmpty) f.copyWith(value: f.value.trim()),
    ];
    if (words.isEmpty && details.isEmpty && photo == null) {
      throw LossReportRejected(
        reason: 'Describe what you lost, or add a photo of one like it.',
      );
    }
    if (words.length > maxTextLength ||
        details.length > maxFields ||
        details.any((f) => f.value.length > maxFieldLength)) {
      throw LossReportRejected(reason: 'Keep the description shorter.');
    }
    final claimant = ScopedSession(session, scope: SessionScope.claimant);
    // One report at a time per person, so reports sent at once can't all
    // be counted before any of them is saved.
    late final LossReport report;
    await whileLocked(
      session,
      'loss-report ${session.authenticated?.userIdentifier}',
      () async {
        final today = await claimant.ownLossReportsFiledSince(
          DateTime.now().toUtc().subtract(const Duration(days: 1)),
        );
        if (today >= maxReportsPerDay) {
          throw LossReportRejected(
            reason:
                'You’ve filed the most reports allowed for today. Search '
                'again from My reports, or ask at a lost-and-found desk.',
          );
        }

        final query = await _query(words, details, photo);
        report = await claimant.insertOwnLossReport(
          text: words,
          fields: details,
          lostAt: lostAt,
          photo: photo,
          textVector: query.text,
          imageVector: query.image,
          embeddingModel: _embedder.model,
        );
      },
    );
    return run(session, report);
  }

  /// Runs the caller's own loss report [reportId] again, against whatever
  /// is listed now.
  Future<LossReportResult> searchAgain(Session session, int reportId) async {
    final claimant = ScopedSession(session, scope: SessionScope.claimant);
    var report = await claimant.ownLossReport(reportId);
    if (report == null) {
      throw LossReportRejected(reason: 'That report is not yours.');
    }
    if (report.embeddingModel != _embedder.model) {
      final query = await _query(
        report.text,
        report.fields,
        await lossReportPhoto(session, report),
      );
      report = await claimant.updateOwnLossVectors(
        report,
        textVector: query.text,
        imageVector: query.image,
        embeddingModel: _embedder.model,
      );
    }
    if (report.alertedAt != null) {
      report = await claimant.clearOwnAlert(report);
    }
    return run(session, report);
  }

  /// Matches [report] and records what it was shown.
  Future<LossReportResult> run(Session session, LossReport report) async {
    final (candidates, skipped) = await matchCandidates(
      session,
      model: _embedder.model,
    );
    if (skipped.isNotEmpty) {
      session.log(
        'Search could not compare ${skipped.length} listed items without a '
        '${_embedder.model} vector; re-embedding them',
        level: LogLevel.warning,
      );
      await ReembedCall.queue(session.serverpod);
    }

    final result = (report.textVector == null && report.imageVector == null)
        ? null
        : match(
            MatchQuery(
              text: report.textVector,
              image: report.imageVector,
              kinds: seekerKinds(report.text, report.fields),
            ),
            candidates,
          );
    final ids = result?.itemIds ?? const <int>[];
    final before = await shownBefore(session, report.id!);
    await recordResultSet(
      session,
      report.id!,
      ids,
      scores: result?.scores,
      cutoff: result?.cutoff,
      rule: result == null ? null : matchRule,
      skipped: skipped,
      droppedByKind: result?.droppedByKind,
    );
    // The desk holding an item this report sees for the first time hears of
    // it: it may have a match.
    for (final itemId in ids) {
      if (before.contains(itemId)) continue;
      await tellDesk(
        session,
        await deskIdOf(session, itemId),
        kind: NoticeKind.reportMayMatch,
        title: 'Report #${report.id} may be for item #$itemId',
        body:
            'A student’s lost-item report may be for item #$itemId. Open it '
            'to compare their words with your record.',
        reportId: report.id,
        itemId: itemId,
        dedupeKey: 'report:${report.id}:item:$itemId',
      );
    }

    // What they already claimed from this report shows as their claim,
    // shown or not: it is no longer listed once released.
    final claimant = ScopedSession(session, scope: SessionScope.claimant);
    final claimed = await claimant.ownClaimedItemIds(report.id!);
    final items = await claimant.summaries(
      ids: {...ids, ...claimed}.toList(),
    );
    return LossReportResult(
      reportId: report.id!,
      items: items,
      yourClaims: claimed.isEmpty ? null : claimed,
    );
  }

  /// How many items the AI suggests to staff looking through the inventory.
  static const closestShown = 5;

  /// The [closestShown] listed items closest to [words] or [photo], closest
  /// first, for staff looking through the inventory at the desk. Staff judge
  /// each one, so this ranks where a seeker's search cuts off: on real
  /// embeddings "red sneaker" scored the red running shoe just under the
  /// seeker cut-off, behind a red book. Not a loss report, so nothing is
  /// recorded.
  Future<List<int>> closest(
    Session session,
    String words,
    Uint8List? photo,
  ) async {
    final (candidates, _) = await matchCandidates(
      session,
      model: _embedder.model,
    );
    if (candidates.isEmpty) return const [];
    final query = await _query(words, const [], photo);
    final scored = [
      for (final c in candidates)
        if (relevance(query, c) case final s when s >= relevanceFloor)
          (c.itemId, s),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (id, _) in scored.take(closestShown)) id];
  }

  Future<MatchQuery> _query(
    String words,
    List<LossField> details,
    Uint8List? photo,
  ) => lossQuery(_embedder, words, details, photo);
}

/// [words] without the way people open a report ("I lost my", "Has anyone
/// found a", "Looking for my"), which every report shares. On real
/// embeddings an opening like that pulls a report towards whichever items
/// have the longest descriptions and away from the owner's: an owner's
/// sneakers ranked below three backpacks until it went. What is left is what
/// the seeker said about the item.
String withoutOpening(String words) {
  var rest = words.trim();
  for (final opening in _openings) {
    final m = opening.firstMatch(rest);
    if (m != null) rest = rest.substring(m.end).trimLeft();
  }
  return rest.isEmpty ? words.trim() : rest;
}

// "my", "a", "the" after an opening, if there.
const _owned = r'(?:(?:my|our|a|an|the|this|some)(?:\s+|$))?';
RegExp _opening(String pattern) =>
    RegExp('^(?:$pattern)$_owned', caseSensitive: false);
final _openings = [
  RegExp(r'^(?:hi|hello|hey)\b[\s,!.]*', caseSensitive: false),
  _opening(
    r"(?:i\s+think\s+)?(?:i|we)(?:'ve|\s+have)?\s+"
    r'(?:lost|left|misplaced|dropped|forgot)(?:\s+behind)?(?:\s+|$)',
  ),
  _opening(
    r'(?:has\s+|did\s+)?(?:anyone|anybody|someone|somebody)\s+'
    r'(?:seen|found|turned\s+in|handed\s+in|picked\s+up)(?:\s+|$)',
  ),
  _opening(r"(?:i'm\s+|i\s+am\s+)?looking\s+for(?:\s+|$)"),
  RegExp(r'^lost\s*[:\-]\s*', caseSensitive: false),
];

/// One query vector from the seeker's own words and the details they are
/// sure of (full weight) and not sure of ([unsureWeight]); a not-sure detail
/// counts for less but never excludes anything. The details go through the
/// same [canonicalText] as found items.
Future<MatchQuery> lossQuery(
  Embedder embedder,
  String words,
  List<LossField> details,
  Uint8List? photo,
) async {
  final parts = <(List<double>, double)>[];
  if (words.isNotEmpty) {
    parts.add((await embedder.text(withoutOpening(words), query: true), 1.0));
  }
  final sure = canonicalText(Canonical.fromLossFields(details, sure: true));
  if (sure.isNotEmpty) {
    parts.add((await embedder.text(sure, query: true), 1.0));
  }
  final unsure = canonicalText(Canonical.fromLossFields(details, sure: false));
  if (unsure.isNotEmpty) {
    parts.add((await embedder.text(unsure, query: true), unsureWeight));
  }

  List<double>? image;
  if (photo != null) {
    try {
      image = await embedder.image(photo);
    } catch (_) {
      // A photo helps but is optional; the words still search.
      if (parts.isEmpty) rethrow;
    }
  }
  return MatchQuery(
    text: parts.isEmpty ? null : combine(parts),
    image: image,
    kinds: seekerKinds(words, details),
  );
}
