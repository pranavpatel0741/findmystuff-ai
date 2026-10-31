import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/claims.dart';

/// Claim review for lost-and-found staff. Only accounts with the admin scope
/// (granted from the admin email list) can call any of this.
class AdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {Scope.admin};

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
}
