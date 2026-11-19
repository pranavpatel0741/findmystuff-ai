import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/agent_access.dart';
import '../services/claims.dart';
import '../services/console.dart';

/// What a staff member's AI assistant may do, over MCP: read the queue,
/// items and claims, set a bin, retry listing an item, and close a claim
/// nobody answered. Every change is audited as that staff member.
///
/// It cannot release, dispose of, export or run retention: those exist only
/// on AdminEndpoint, which agent tokens cannot call (I4).
///
/// Sealed detail and claimant answers go to the assistant, and so to an
/// outside AI company, only when the server setting agentShareSealedDetail
/// is "true". By default it gets statuses, counts, categories, places and
/// bins.
class StaffAgentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {Scope.admin, AgentAccess.staff};

  static bool _share(Session session) =>
      session.passwords['agentShareSealedDetail'] == 'true';

  Future<AdminOverview> overview(Session session) =>
      Console(session).overview();

  /// [filter]: "received", "flagged", "disposal" or "all".
  Future<List<AgentItemView>> items(Session session, String filter) async => [
    for (final v in await Console(session).items(filter))
      itemView(v, share: _share(session)),
  ];

  Future<AgentItemView> item(Session session, int itemId) async =>
      itemView(await Console(session).item(itemId), share: _share(session));

  /// Claims at the caller's desk. Never who the claimant is: the console's
  /// queue names them for staff, so only these fields are passed on.
  Future<List<ClaimQueueEntry>> claimQueue(Session session) async => [
    for (final c in await Claims(session).queue())
      ClaimQueueEntry(
        claimId: c.claimId,
        itemId: c.itemId,
        category: c.category,
        status: c.status,
        openedAt: c.openedAt,
        heldAt: c.heldAt,
        collectBy: c.collectBy,
        collectedAt: c.collectedAt,
      ),
  ];

  /// Where a claim stands and how strong its evidence is. Never who the
  /// claimant is.
  Future<AgentClaimView> claimStatus(Session session, int claimId) async =>
      claimView(
        await Claims(session).packet(claimId),
        share: _share(session),
      );

  /// What an assistant sees of a claim. [share] adds the per-question
  /// detail and the claimant's answers.
  static AgentClaimView claimView(
    EvidencePacket p, {
    required bool share,
  }) => AgentClaimView(
    claimId: p.claimId,
    itemId: p.itemId,
    category: p.category,
    status: p.status,
    openedAt: p.openedAt,
    questionsAsked: p.answers.length,
    consistent: p.consistent,
    required: p.required,
    passed: p.passed,
    tier: p.tier,
    tierReason: p.tierReason,
    reportPredatesListing: p.reportPredatesListing,
    answers: share ? p.answers : null,
  );

  Future<AgentItemView> setBin(Session session, int itemId, String bin) async =>
      itemView(
        await Console(session).setBin(itemId, bin),
        share: _share(session),
      );

  /// Runs listing again for an item stuck before it was listed.
  Future<void> retryListing(Session session, int itemId) =>
      Console(session).retryPipeline(itemId);

  /// Closes a claim whose claimant never answered the questions. Any other
  /// claim is refused: those decisions belong to a person in the console.
  Future<void> closeUnansweredClaim(
    Session session,
    int claimId,
    String? reason,
  ) => Claims(session).closeUnanswered(claimId, reason: reason);

  /// What an assistant sees of an item. [share] adds the sealed detail.
  static AgentItemView itemView(AdminItemView v, {required bool share}) =>
      AgentItemView(
        id: v.id,
        category: v.category,
        status: v.status,
        location: v.location,
        heldAt: v.heldAt,
        bin: v.bin,
        intakeDate: v.intakeDate,
        listedAt: v.firstPublicVisibility,
        personalDetailsFlagged: v.personalDetailsInFrames.isNotEmpty,
        unverifiable: v.unverifiable,
        dueForDisposal: v.dueForDisposal,
        sealedDetail: share
            ? [...v.features, for (final c in v.contentsInside) 'inside: $c']
            : null,
      );
}
