import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/agent_access.dart';

/// Reports, as seen by a signed-in user. Their own reports come back whole;
/// anyone else's come back as an [ItemSummary] (I1). All item data goes
/// through a claimant-scoped [ScopedSession].
///
/// Read-only on purpose: once handed in, a found item changes state only
/// through the intake pipeline and the staff console, both audited (I6).
/// Found items are handed in through IntakeEndpoint; searching is
/// SearchEndpoint.
class ItemsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  static ScopedSession _claimant(Session session) =>
      ScopedSession(session, scope: SessionScope.claimant);

  /// Get a single item by ID
  Future<ItemSummary?> getById(Session session, int id) {
    return _claimant(session).summary(id);
  }

  /// Get all reports by current user
  Future<List<Item>> getMyReports(Session session) {
    return _claimant(session).ownItems();
  }
}
