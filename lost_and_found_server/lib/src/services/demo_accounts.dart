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

/// Sets the password of the email sign-in [email]. Tests give their own.
typedef SetEmailPassword =
    Future<void> Function(
      Session session, {
      required String email,
      required String password,
    });

Future<void> _setPassword(
  Session session, {
  required String email,
  required String password,
}) => AuthServices.getIdentityProvider<EmailIdp>().admin.setPassword(
  session,
  email: email,
  password: password,
);

/// Makes [accounts] match the setting, which is the truth for a demo's
/// accounts: each missing one is created, and each existing one gets the
/// setting's password, so a new password in the accounts sheet replaces an
/// old one at the next start-up. Accounts not in the setting are never
/// touched. Returns the emails created.
Future<List<String>> syncDemoAccounts(
  Session session,
  Map<String, String> accounts, {
  AddEmailSignIn addSignIn = _emailSignIn,
  SetEmailPassword setPassword = _setPassword,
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
    if (existing.contains(email)) {
      try {
        await setPassword(session, email: email, password: password);
      } catch (e) {
        session.log(
          'A demo account\'s password was not set: ${withoutAddress('$e', email)}',
        );
      }
      continue;
    }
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
