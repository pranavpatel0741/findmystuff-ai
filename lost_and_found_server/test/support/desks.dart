import 'dart:math';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';

// Desk names are unique, and test files run at once, each inside its own
// transaction: two files adding the same desk would wait on each other. So
// each file (each isolate) gets its own names.
final _run = Random().nextInt(1 << 30).toRadixString(36);
final marino = 'Marino Center front desk $_run';
final snell = 'Snell Library desk $_run';

/// Puts [user] at desk [name] (this file's Marino desk unless given),
/// creating the desk if new, as the `desks` setting does at start-up.
/// Returns the desk's id.
Future<int> joinDesk(Session session, String user, [String? name]) async {
  final deskName = name ?? marino;
  final id = UuidValue.fromString(user);
  final desk =
      await Desk.db.findFirstRow(
        session,
        where: (t) => t.name.equals(deskName),
      ) ??
      await Desk.db.insertRow(session, Desk(name: deskName, active: true));
  await DeskStaff.db.deleteWhere(
    session,
    where: (t) => t.authUserId.equals(id),
  );
  await DeskStaff.db.insertRow(
    session,
    DeskStaff(deskId: desk.id!, authUserId: id),
  );
  return desk.id!;
}
