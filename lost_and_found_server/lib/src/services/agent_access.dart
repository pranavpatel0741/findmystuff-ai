import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';

/// Who is calling: a person in the app, or an AI assistant acting for one.
abstract final class AgentAccess {
  /// Every account signed in to the app carries this, and agent tokens
  /// never do. App endpoints require it, so Serverpod itself turns an agent
  /// away from them before any of our code runs.
  static const person = Scope('person');

  /// A staff member's AI assistant, over MCP.
  static const staff = Scope('agent:staff');

  /// A student's campus agent, over A2A.
  static const search = Scope('agent:search');

  static bool isAgentScope(Scope scope) =>
      scope.name?.startsWith('agent:') ?? false;
}

/// Wraps the server's sign-in check so a normal app sign-in carries
/// [AgentAccess.person] and an agent token never does. Added on every
/// request rather than stored, so it cannot go stale in a sign-in made
/// before it existed, and no one has to sign in again.
AuthenticationHandler withPersonScope(AuthenticationHandler verify) =>
    (session, key) async {
      final info = await verify(session, key);
      if (info == null || info.scopes.any(AgentAccess.isAgentScope)) {
        return info;
      }
      return AuthenticationInfo(info.userIdentifier, {
        ...info.scopes,
        AgentAccess.person,
      }, authId: info.authId);
    };

/// Long-lived, revocable sign-ins for an AI assistant acting for one person,
/// built on Serverpod's server-side sessions: only a hash is stored, each
/// token expires, and its owner can revoke it at any time.
///
/// A staff token can do what [StaffAgentEndpoint] allows and nothing else
/// (no release, disposal, retention or export); a student token, only
/// searching as that student.
class AgentTokens {
  AgentTokens(this._session);

  final Session _session;

  /// Set at start-up when `serverSideSessionKeyHashPepper` is configured.
  /// Without it, agent access is off and creating a token says so.
  static ServerSideSessions? sessions;

  static const maxDays = 30;
  static const maxPerPerson = 5;

  /// Unused this long, a token stops working on its own.
  static const idleTimeout = Duration(days: 14);

  static const _method = 'agent';

  ServerSideSessions get _sessions =>
      sessions ??
      (throw AgentNotAllowed(
        reason: 'Assistant access isn’t set up on this server.',
      ));

  UuidValue get _me => _session.authenticated!.authUserId;

  /// Creates a token of [kind] for the caller. A staff token needs the
  /// caller to be staff.
  Future<AgentTokenCreated> create({
    required AgentKind kind,
    required String label,
    required int days,
  }) async {
    final scopes = _session.authenticated!.scopes;
    if (kind == AgentKind.staff && !scopes.contains(Scope.admin)) {
      throw AgentNotAllowed(
        reason: 'Only staff can connect a staff assistant.',
      );
    }
    final name = label.trim();
    if (name.isEmpty || name.length > 40) {
      throw AgentNotAllowed(reason: 'Give the assistant a short name.');
    }
    if (days < 1 || days > maxDays) {
      throw AgentNotAllowed(reason: 'Choose 1 to $maxDays days.');
    }
    if ((await mine()).length >= maxPerPerson) {
      throw AgentNotAllowed(
        reason: 'You already have $maxPerPerson; revoke one first.',
      );
    }
    final now = DateTime.now().toUtc();
    final success = await _sessions.createSession(
      _session,
      authUserId: _me,
      method: '$_method:${kind.name}:$name',
      scopes: switch (kind) {
        AgentKind.staff => {Scope.admin, AgentAccess.staff},
        AgentKind.search => {AgentAccess.search},
      },
      expiresAt: now.add(Duration(days: days)),
      expireAfterUnusedFor: idleTimeout,
    );
    final created = (await mine()).firstWhere(
      (t) => t.label == name && t.kind == kind,
    );
    await auditAgentToken(_session, _me, 'created ${kind.name} token "$name"');
    return AgentTokenCreated(token: success.token, info: created);
  }

  /// The caller's agent tokens, newest first.
  Future<List<AgentToken>> mine() async {
    final all = await _sessions.listSessions(_session, authUserId: _me);
    final tokens = [
      for (final s in all)
        if (_parse(s.method) case (final kind, final label))
          AgentToken(
            id: s.id,
            kind: kind,
            label: label,
            created: s.created,
            lastUsed: s.lastUsed,
            expiresAt: s.expiresAt,
          ),
    ]..sort((a, b) => b.created.compareTo(a.created));
    return tokens;
  }

  /// Revokes one of the caller's tokens; the next call with it fails.
  Future<void> revoke(UuidValue id) async {
    final token = (await mine()).where((t) => t.id == id).firstOrNull;
    if (token == null) {
      throw AgentNotAllowed(reason: 'That assistant isn’t yours.');
    }
    await _sessions.revokeSession(_session, serverSideSessionId: id);
    await auditAgentToken(
      _session,
      _me,
      'revoked ${token.kind.name} token "${token.label}"',
    );
  }

  static (AgentKind, String)? _parse(String method) {
    final parts = method.split(':');
    if (parts.length < 3 || parts.first != _method) return null;
    final kind = AgentKind.values.where((k) => k.name == parts[1]).firstOrNull;
    return kind == null ? null : (kind, parts.sublist(2).join(':'));
  }
}
