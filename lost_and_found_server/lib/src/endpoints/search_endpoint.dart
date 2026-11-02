import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/loss_search.dart';
import '../services/photo.dart';
import '../services/agent_access.dart';

/// The seeker's search: describe what you lost (sure or not sure of each
/// detail, optionally a photo of one like it) and get back the published
/// found items that could be it, in intake-date order, with no scores.
class SearchEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  Future<LossReportResult> fileLossReport(
    Session session, {
    required String text,
    required List<LossField> fields,
    String? photo,
    DateTime? lostAt,
  }) {
    final bytes = photo == null ? null : _photo(photo);
    return LossSearch.withGemini(
      session,
      (search) => search.file(
        session,
        text: text,
        fields: fields,
        photo: bytes,
        lostAt: lostAt,
      ),
    );
  }

  /// Runs one of the caller's own reports again, against what is listed
  /// now.
  Future<LossReportResult> searchAgain(Session session, int reportId) =>
      LossSearch.withGemini(
        session,
        (search) => search.searchAgain(session, reportId),
      );

  Future<List<LossReport>> myLossReports(Session session) =>
      ScopedSession(session, scope: SessionScope.claimant).ownLossReports();

  /// Stops re-matching one of the caller's reports: they found it, or gave
  /// up.
  Future<void> closeLossReport(Session session, int reportId) async {
    final closed = await ScopedSession(
      session,
      scope: SessionScope.claimant,
    ).closeOwnLossReport(reportId);
    if (closed == null) {
      throw LossReportRejected(reason: 'That report is not yours.');
    }
  }

  static Uint8List _photo(String base64Photo) {
    try {
      return decodePhoto(base64Photo);
    } on PhotoProblem catch (p) {
      throw LossReportRejected(reason: p.reason);
    }
  }
}
