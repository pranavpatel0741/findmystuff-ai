import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';

/// The People & desks page for staff: every open desk, and up to [limit]
/// accounts by email with their name, role and desk. Read-only: who is staff
/// comes from [admins] (the adminEmails setting) and who works where from
/// the desks setting, both applied at start-up.
Future<PeopleView> listPeople(
  Session session, {
  required Set<String> admins,
  int limit = 500,
}) async {
  final accounts = await EmailAccount.db.find(
    session,
    orderBy: (t) => t.email,
    limit: limit + 1,
  );
  final more = accounts.length > limit;
  final shown = accounts.take(limit).toList();
  final ids = {for (final a in shown) a.authUserId};
  final names = {
    for (final p in await UserProfile.db.find(
      session,
      where: (t) => t.authUserId.inSet(ids),
    ))
      p.authUserId: p.name,
  };
  final desks = await Desk.db.find(
    session,
    where: (t) => t.active.equals(true),
    orderBy: (t) => t.name,
  );
  final deskName = {for (final d in desks) d.id!: d.name};
  final deskOf = {
    for (final s in await DeskStaff.db.find(
      session,
      where: (t) => t.authUserId.inSet(ids),
    ))
      s.authUserId: deskName[s.deskId],
  };
  return PeopleView(
    desks: [
      for (final d in desks)
        DeskInfo(name: d.name, location: d.location, hours: d.hours),
    ],
    accounts: [
      for (final a in shown)
        PersonView(
          email: a.email,
          name: names[a.authUserId],
          staff: admins.contains(a.email.toLowerCase()),
          desk: deskOf[a.authUserId],
        ),
    ],
    more: more,
  );
}
