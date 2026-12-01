import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'notify.dart' show withoutAddress;

/// Ready-made accounts for a hosted demo, where nobody signs up: the
/// `demoAccounts` setting, "email password" pairs separated by ";" or new
/// lines. Which are staff, and at which desk, comes from the adminEmails
/// and desks settings as for any account.
Map<String, String> demoAccountsFrom(String? setting) => {
  for (final entry in (setting ?? '').split(RegExp(r'[;\n]')))
    if (entry.trim().split(RegExp(r'\s+')) case [
      final email,
      final password,
    ] when email.contains('@') && password.isNotEmpty)
      email.toLowerCase(): password,
};

/// Whether people can make their own accounts: the server setting
/// signUpOpen. On unless it is "false"; a demo turns it off, since sign-up
/// and password reset need email. Tests replace it.
bool Function(Session session) signUpOpen = (session) =>
    session.passwords['signUpOpen']?.trim().toLowerCase() != 'false';

/// Adds an email sign-in for user [authUserId]. Tests give their own.
typedef AddEmailSignIn =
    Future<void> Function(
      Session session, {
      required UuidValue authUserId,
      required String email,
      required String password,
      required Transaction transaction,
    });

Future<void> _emailSignIn(
  Session session, {
  required UuidValue authUserId,
  required String email,
  required String password,
  required Transaction transaction,
}) => AuthServices.getIdentityProvider<EmailIdp>().admin
    .createEmailAuthentication(
      session,
      authUserId: authUserId,
      email: email,
      password: password,
      transaction: transaction,
    );

/// Creates each of [accounts] that does not exist yet. An existing account
/// is left as it is, password included, so running it at every start-up
/// changes nothing. Returns the emails created.
Future<List<String>> syncDemoAccounts(
  Session session,
  Map<String, String> accounts, {
  AddEmailSignIn addSignIn = _emailSignIn,
}) async {
  if (accounts.isEmpty) return const [];
  final existing = {
    for (final a in await EmailAccount.db.find(
      session,
      where: (t) => t.email.inSet(accounts.keys.toSet()),
    ))
      a.email.toLowerCase(),
  };
  final created = <String>[];
  for (final MapEntry(key: email, value: password) in accounts.entries) {
    if (existing.contains(email)) continue;
    try {
      await session.db.transaction((transaction) async {
        final user = await const AuthUsers().create(
          session,
          transaction: transaction,
        );
        await addSignIn(
          session,
          authUserId: user.id,
          email: email,
          password: password,
          transaction: transaction,
        );
      });
      created.add(email);
    } catch (e) {
      // Another server starting at the same moment made it first. Logged
      // without the address.
      session.log(
        'A demo account was not created: ${withoutAddress('$e', email)}',
      );
    }
  }
  return created;
}
