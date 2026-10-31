import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'match.dart';

/// The seeker's side of search: file a loss report, turn it into a query,
/// match it against listed found items, and record what was shown.
///
/// Seekers only ever get [ItemSummary]s back, in intake-date order. Every
/// run is recorded, including the ones that find nothing (I6).
class LossSearch {
  LossSearch(this._embedder);

  static const maxTextLength = 2000;
  static const maxFieldLength = 200;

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
        details.any((f) => f.value.length > maxFieldLength)) {
      throw LossReportRejected(reason: 'Keep the description shorter.');
    }

    final query = await _query(words, details, photo);
    final report =
        await ScopedSession(
          session,
          scope: SessionScope.claimant,
        ).insertOwnLossReport(
          text: words,
          fields: details,
          lostAt: lostAt,
          photo: photo,
          textVector: query.text,
          imageVector: query.image,
          embeddingModel: _embedder.model,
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
    return run(session, report);
  }

  /// Matches [report] and records what it was shown.
  Future<LossReportResult> run(Session session, LossReport report) async {
    final (candidates, skipped) = await matchCandidates(
      session,
      model: _embedder.model,
    );
    if (skipped > 0) {
      session.log(
        'Search skipped $skipped listed items without a '
        '${_embedder.model} vector',
        level: LogLevel.warning,
      );
    }

    final ids = (report.textVector == null && report.imageVector == null)
        ? <int>[]
        : match(
            MatchQuery(text: report.textVector, image: report.imageVector),
            candidates,
          );
    await recordResultSet(session, report.id!, ids);

    final items = await ScopedSession(
      session,
      scope: SessionScope.claimant,
    ).summaries(ids: ids);
    return LossReportResult(reportId: report.id!, items: items);
  }

  Future<MatchQuery> _query(
    String words,
    List<LossField> details,
    Uint8List? photo,
  ) => lossQuery(_embedder, words, details, photo);
}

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
    parts.add((await embedder.text(words, query: true), 1.0));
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
  return MatchQuery(text: parts.isEmpty ? null : combine(parts), image: image);
}
