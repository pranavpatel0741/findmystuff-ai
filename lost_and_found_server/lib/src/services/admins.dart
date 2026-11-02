import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

/// Who may review claims and sign releases: the emails listed in the
/// `adminEmails` password (config/passwords.yaml or the matching
/// environment variable), separated by commas or spaces.
Set<String> adminEmailsFrom(String? raw) => {
  for (final e in (raw ?? '').split(RegExp(r'[,\s]+')))
    if (e.trim().isNotEmpty) e.trim().toLowerCase(),
};

/// Signs a user out everywhere: every app sign-in and every agent token.
typedef SignOutEverywhere =
    Future<void> Function(
      Session session,
      UuidValue authUserId,
      Transaction? transaction,
    );

/// Gives Serverpod's admin scope to each of [accounts] (email to auth user)
/// whose email is in [adminEmails], and takes it away from the rest.
///
/// A sign-in keeps the scopes it started with, so someone added to the list
/// gets staff access when they next sign in. Someone removed is signed out
/// everywhere at once with [signOut], so staff access ends immediately,
/// assistants' tokens included.
///
/// Pass the [transaction] that created an account still being set up: the
/// new user is not visible outside it until it commits.
Future<void> applyAdminList(
  Session session, {
  required Map<String, UuidValue> accounts,
  required Set<String> adminEmails,
  SignOutEverywhere? signOut,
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
    final isAdmin = scopes.contains(Scope.admin);
    final shouldBe = adminEmails.contains(email.toLowerCase());
    if (isAdmin == shouldBe) continue;
    final updated = {...scopes};
    if (shouldBe) {
      updated.add(Scope.admin);
    } else {
      updated.remove(Scope.admin);
    }
    await users.update(
      session,
      authUserId: id,
      scopes: updated,
      transaction: transaction,
    );
    if (!shouldBe) await signOut?.call(session, id, transaction);
  }
}

/// Brings every email account in line with the admin list. Run at start-up,
/// so editing the list and restarting the server is enough.
Future<void> syncAdminScopes(
  Session session,
  Set<String> adminEmails, {
  SignOutEverywhere? signOut,
}) async {
  final accounts = await EmailAccount.db.find(session);
  await applyAdminList(
    session,
    accounts: {for (final a in accounts) a.email: a.authUserId},
    adminEmails: adminEmails,
    signOut: signOut,
  );
}
