import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' hide UserProfile;
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart' show UserProfile;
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

/// A ready-made account's name, from its address: "marino.desk@…" is
/// "Marino Desk" and "alex@…" is "Alex".
String demoNameFrom(String email) => email
    .split('@')
    .first
    .split(RegExp(r'[._+-]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');

/// Gives each of the demo's ready-made accounts ([emails]) that has no
/// profile one for its role, so it opens ready to use with nothing to fill
/// in: a name from its address, and for desk staff their desk's location
/// ([desks] and [places], from the desks setting) as the address. A profile
/// that exists, made or edited by its person, is never changed. Returns the
/// emails given one.
Future<List<String>> syncDemoProfiles(
  Session session,
  Iterable<String> emails, {
  Map<String, Set<String>> desks = const {},
  Map<String, ({String? location, String? hours})> places = const {},
}) async {
  final wanted = {for (final e in emails) e.toLowerCase()};
  if (wanted.isEmpty) return const [];
  final made = <String>[];
  for (final account in await EmailAccount.db.find(
    session,
    where: (t) => t.email.inSet(wanted),
  )) {
    final existing = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(account.authUserId),
    );
    if (existing != null) continue;
    final email = account.email.toLowerCase();
    final desk = [
      for (final MapEntry(key: name, value: staff) in desks.entries)
        if (staff.contains(email)) name,
    ].firstOrNull;
    try {
      await UserProfile.db.insertRow(
        session,
        UserProfile(
          authUserId: account.authUserId,
          name: demoNameFrom(email),
          fullAddress: desk == null ? null : (places[desk]?.location ?? desk),
          city: '',
          state: '',
          country: '',
        ),
      );
      made.add(email);
    } catch (e) {
      // Another server starting at the same moment made it first.
      session.log(
        'A demo profile was not made: ${withoutAddress('$e', email)}',
      );
    }
  }
  return made;
}
