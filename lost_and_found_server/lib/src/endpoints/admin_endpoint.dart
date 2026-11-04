import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/claims.dart';
import '../services/console.dart';
import '../services/agent_access.dart';

/// Claim review for lost-and-found staff. Only accounts with the admin scope
/// (granted from the admin email list) can call any of this.
class AdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Staff signed in to the app; a staff AI assistant uses
  /// StaffAgentEndpoint, which has no release, disposal or export.
  @override
  Set<Scope> get requiredScopes => {Scope.admin, AgentAccess.person};

  Future<List<ClaimQueueEntry>> claimQueue(Session session) =>
      Claims(session).queue();

  Future<EvidencePacket> evidencePacket(Session session, int claimId) =>
      Claims(session).packet(claimId);

  /// Signs a release. [possessionProof]: the claimant showed it was theirs
  /// in person (the device unlocked, the serial matched a receipt).
  Future<void> release(
    Session session,
    int claimId, {
    required bool possessionProof,
    String? reason,
  }) => Claims(session).decide(
    claimId,
    release: true,
    possessionProof: possessionProof,
    reason: reason,
  );

  Future<void> reject(Session session, int claimId, {String? reason}) =>
      Claims(session).decide(claimId, release: false, reason: reason);

  /// Lets the claimant try once more, started in person.
  Future<void> allowRetry(Session session, int claimId) =>
      Claims(session).allowRetry(claimId);

  // ---- Loss reports ----

  /// Open loss reports, newest first. People only, like everything here.
  Future<List<ReportView>> openReports(Session session) =>
      Console(session).openReports();

  /// A loss report and the items it was shown, with match notes: which of
  /// the seeker's words each item's record agrees with. Staff-only.
  Future<ReportMatches> reportMatches(Session session, int reportId) =>
      Console(session).reportMatches(reportId);

  // ---- Items ----

  Future<AdminOverview> overview(Session session) =>
      Console(session).overview();

  /// [filter]: "received", "flagged", "disposal", or "all".
  Future<List<AdminItemView>> items(Session session, String filter) =>
      Console(session).items(filter);

  Future<AdminItemView> item(Session session, int itemId) =>
      Console(session).item(itemId);

  Future<AdminItemView> setBin(Session session, int itemId, String? bin) =>
      Console(session).setBin(itemId, bin);

  /// Records a detail staff wrote down from the item itself, asked about as
  /// a [kind] question (contents, marking, attachment, damage, writing,
  /// brand or other). People only: no assistant can change what proves
  /// ownership.
  Future<AdminItemView> addPrivateDetail(
    Session session,
    int itemId,
    String kind,
    String detail,
  ) => Console(session).addPrivateDetail(itemId, kind, detail);

  Future<AdminItemView> removePrivateDetail(
    Session session,
    int itemId,
    int detailId,
  ) => Console(session).removePrivateDetail(itemId, detailId);

  /// Runs the intake pipeline again for an item stuck in received.
  Future<void> retryPipeline(Session session, int itemId) =>
      Console(session).retryPipeline(itemId);

  /// Records that staff disposed of an item, and purges its photos and
  /// sealed detail.
  Future<void> disposeItem(Session session, int itemId, {String? note}) =>
      Console(session).dispose(itemId, note: note);

  /// Items as CSV: the export allow-list's columns only.
  Future<String> exportItemsCsv(Session session) =>
      Console(session).exportCsv();

  /// Runs the retention policy now instead of waiting for the daily run.
  Future<RetentionReport> runRetention(Session session) =>
      Console(session).retention();
}
