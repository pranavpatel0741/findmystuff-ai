import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/agent_access.dart';

/// Connecting an AI assistant: a person signed in to the app creates a
/// token for it, sees their tokens, and revokes one. An assistant can never
/// create or revoke tokens itself.
class AgentAccessEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  /// A new token for an assistant named [label], valid for [days] (at most
  /// 30). The secret is in the result, shown this once.
  Future<AgentTokenCreated> createToken(
    Session session,
    AgentKind kind,
    String label,
    int days,
  ) => AgentTokens(session).create(kind: kind, label: label, days: days);

  Future<List<AgentToken>> myTokens(Session session) =>
      AgentTokens(session).mine();

  Future<void> revokeToken(Session session, UuidValue id) =>
      AgentTokens(session).revoke(id);
}
