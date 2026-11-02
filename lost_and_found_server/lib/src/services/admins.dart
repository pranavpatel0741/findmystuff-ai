import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import 'agent_access.dart';

/// Who may review claims and sign releases: the emails listed in the
/// `adminEmails` password (config/passwords.yaml or the matching
/// environment variable), separated by commas or spaces.
Set<String> adminEmailsFrom(String? raw) => {
  for (final e in (raw ?? '').split(RegExp(r'[,\s]+')))
    if (e.trim().isNotEmpty) e.trim().toLowerCase(),
};

/// Gives every one of [accounts] (email to auth user) the
/// [AgentAccess.person] scope that app endpoints require, and Serverpod's
/// admin scope to those whose email is in [adminEmails], taking it away
/// from the rest. A changed scope reaches the user's app the next time
/// their sign-in refreshes.
///
/// Pass the [transaction] that created an account still being set up: the
/// new user is not visible outside it until it commits.
Future<void> applyAdminList(
  Session session, {
  required Map<String, UuidValue> accounts,
  required Set<String> adminEmails,
  Transaction? transaction,
}) async {
  const users = AuthUsers();
  for (final MapEntry(key: email, value: id) in accounts.entries) {
    final user = await users.get(
      session,
      authUserId: id,
      transaction: transaction,
    );
    final scopes = {
      for (final name in user.scopeNames) Scope(name),
    };
    final updated = {...scopes, AgentAccess.person};
    if (adminEmails.contains(email.toLowerCase())) {
      updated.add(Scope.admin);
    } else {
      updated.remove(Scope.admin);
    }
    if (updated.length == scopes.length && updated.containsAll(scopes)) {
      continue;
    }
    await users.update(
      session,
      authUserId: id,
      scopes: updated,
      transaction: transaction,
    );
  }
}

/// Brings every email account in line with the admin list. Run at start-up,
/// so editing the list and restarting the server is enough.
Future<void> syncAdminScopes(Session session, Set<String> adminEmails) async {
  final accounts = await EmailAccount.db.find(session);
  await applyAdminList(
    session,
    accounts: {for (final a in accounts) a.email: a.authUserId},
    adminEmails: adminEmails,
  );
}
