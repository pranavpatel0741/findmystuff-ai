import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/agent_access.dart';

/// Found items, as a signed-in user may see them: an [ItemSummary] (I1),
/// read through a claimant-scoped [ScopedSession].
///
/// Read-only on purpose: a found item changes state only through desk
/// intake (IntakeEndpoint), the intake pipeline and the staff console, all
/// audited (I6). Searching is SearchEndpoint.
class ItemsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  /// One item's summary by id.
  Future<ItemSummary?> getById(Session session, int id) {
    return ScopedSession(session, scope: SessionScope.claimant).summary(id);
  }
}
