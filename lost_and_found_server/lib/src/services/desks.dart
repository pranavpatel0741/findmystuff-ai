import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';

/// The lost-and-found desks and who staffs them, from the `desks` password
/// (config/passwords.yaml or SERVERPOD_PASSWORD_desks): entries separated
/// by semicolons or new lines, each a desk name, optionally `|` where it is
/// and `|` when it is open, then `=` and its staff emails separated by commas
/// or spaces:
///
///     Marino Center front desk | Marino Center, 1st floor | 6am to 11pm = a@x.edu, b@x.edu; Snell Library desk = c@x.edu
///
/// Returns each desk's staff emails, lower-cased, in the order listed. Someone
/// listed at two desks works at the first, since staff have one desk each.
Map<String, Set<String>> desksFrom(String? raw) {
  final desks = <String, Set<String>>{};
  final placed = <String>{};
  for (final (name, _, emails) in _entries(raw)) {
    final staff = desks.putIfAbsent(name, () => {});
    for (final e in emails.split(RegExp(r'[,\s]+'))) {
      final email = e.trim().toLowerCase();
      if (email.isNotEmpty && placed.add(email)) staff.add(email);
    }
  }
  return desks;
}

/// Where each desk in the `desks` setting is and when it is open, if the
/// setting says. The first entry for a desk wins.
Map<String, ({String? location, String? hours})> deskPlacesFrom(String? raw) {
  final places = <String, ({String? location, String? hours})>{};
  for (final (name, place, _) in _entries(raw)) {
    places.putIfAbsent(name, () => place);
  }
  return places;
}

/// Each entry of the `desks` setting: the desk's name, where and when, and
/// the text after `=`.
Iterable<(String, ({String? location, String? hours}), String)> _entries(
  String? raw,
) sync* {
  String? part(List<String> parts, int i) {
    final p = i < parts.length ? _tidy(parts[i]) : '';
    return p.isEmpty ? null : p;
  }

  for (final entry in (raw ?? '').split(RegExp(r'[;\n]'))) {
    final split = entry.indexOf('=');
    if (split < 0) continue;
    final parts = entry.substring(0, split).split('|');
    final name = _tidy(parts.first);
    if (name.isEmpty) continue;
    yield (
      name,
      (location: part(parts, 1), hours: part(parts, 2)),
      entry.substring(split + 1),
    );
  }
}

String _tidy(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Puts each of [accounts] (email to auth user) at the desk [desks] lists
/// them at, and takes everyone else off their desk. The desks themselves are
/// created if new. Pass the [transaction] that created an account still being
/// set up: the new user is not visible outside it until it commits.
Future<void> applyDeskList(
  Session session, {
  required Map<String, UuidValue> accounts,
  required Map<String, Set<String>> desks,
  Transaction? transaction,
}) async {
  final ids = await _ensureDesks(session, desks.keys, transaction);
  final deskOf = {
    for (final MapEntry(key: name, value: staff) in desks.entries)
      for (final email in staff) email: ids[name]!,
  };
  for (final MapEntry(key: email, value: user) in accounts.entries) {
    final deskId = deskOf[email.toLowerCase()];
    final current = await DeskStaff.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(user),
      transaction: transaction,
    );
    if (current?.deskId == deskId) continue;
    if (current != null) {
      await DeskStaff.db.deleteRow(session, current, transaction: transaction);
    }
    if (deskId != null) {
      await DeskStaff.db.insertRow(
        session,
        DeskStaff(deskId: deskId, authUserId: user),
        transaction: transaction,
      );
    }
  }
}

/// Brings the desks and every email account in line with [desks], and each
/// desk's location and hours with [places]. Run at start-up, so editing the
/// setting and restarting the server is enough. A desk no longer listed is
/// marked inactive; its items stay with it until staff move them.
Future<void> syncDesks(
  Session session,
  Map<String, Set<String>> desks, {
  Map<String, ({String? location, String? hours})> places = const {},
}) async {
  await Desk.db.updateWhere(
    session,
    columnValues: (t) => [t.active(false)],
    where: (t) => desks.isEmpty
        ? t.active.equals(true)
        : t.active.equals(true) & t.name.notInSet(desks.keys.toSet()),
  );
  final accounts = await EmailAccount.db.find(session);
  await applyDeskList(
    session,
    accounts: {for (final a in accounts) a.email: a.authUserId},
    desks: desks,
  );
  for (final name in desks.keys) {
    final place = places[name];
    await Desk.db.updateWhere(
      session,
      columnValues: (t) => [
        t.location(place?.location),
        t.hours(place?.hours),
      ],
      where: (t) => t.name.equals(name),
    );
  }
}

/// Every active desk as anyone may see it, by name.
Future<List<DeskInfo>> deskList(Session session) async => [
  for (final d in await Desk.db.find(
    session,
    where: (t) => t.active.equals(true),
    orderBy: (t) => t.name,
  ))
    DeskInfo(name: d.name, location: d.location, hours: d.hours),
];

/// Active desks by name, created or reactivated as needed.
Future<Map<String, int>> _ensureDesks(
  Session session,
  Iterable<String> names,
  Transaction? transaction,
) async {
  final ids = <String, int>{};
  for (final name in names) {
    final existing = await Desk.db.findFirstRow(
      session,
      where: (t) => t.name.equals(name),
      transaction: transaction,
    );
    if (existing == null) {
      final created = await Desk.db.insertRow(
        session,
        Desk(name: name, active: true),
        transaction: transaction,
      );
      ids[name] = created.id!;
      continue;
    }
    if (!existing.active) {
      await Desk.db.updateById(
        session,
        existing.id!,
        columnValues: (t) => [t.active(true)],
        transaction: transaction,
      );
    }
    ids[name] = existing.id!;
  }
  return ids;
}
