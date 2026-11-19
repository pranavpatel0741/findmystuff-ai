import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/desks.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Desks from the setting', (sessionBuilder, endpoints) {
    const users = AuthUsers();

    Future<UuidValue> account(Session session, String email) async {
      final id = (await users.create(session)).id;
      await EmailAccount.db.insertRow(
        session,
        EmailAccount(authUserId: id, email: email, passwordHash: 'unused'),
      );
      return id;
    }

    Future<String?> deskOf(Session session, UuidValue user) async {
      final link = await DeskStaff.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(user),
      );
      return link == null
          ? null
          : (await Desk.db.findById(session, link.deskId))?.name;
    }

    test('start-up puts listed staff at their desk; others at none', () async {
      final session = sessionBuilder.build();
      final a = await account(session, 'a@uni.edu');
      final b = await account(session, 'b@uni.edu');
      final student = await account(session, 'student@uni.edu');

      await syncDesks(
        session,
        desksFrom('Marino = A@uni.edu; Snell = b@uni.edu'),
      );
      expect(await deskOf(session, a), 'Marino');
      expect(await deskOf(session, b), 'Snell');
      expect(await deskOf(session, student), isNull);

      // b moves desk, a leaves, Marino is no longer listed.
      await syncDesks(session, desksFrom('Snell = a@uni.edu'));
      expect(await deskOf(session, a), 'Snell');
      expect(await deskOf(session, b), isNull);
      final marino = await Desk.db.findFirstRow(
        session,
        where: (t) => t.name.equals('Marino'),
      );
      expect(marino?.active, isFalse, reason: 'kept for the items it holds');

      await syncDesks(session, desksFrom('Marino = b@uni.edu'));
      expect(
        (await Desk.db.findById(session, marino!.id!))?.active,
        isTrue,
        reason: 'listed again',
      );
      expect(await deskOf(session, b), 'Marino');
    });

    test('anyone can see where each desk is and when it is open', () async {
      final session = sessionBuilder.build();
      const raw =
          'Marino | Marino Center, 1st floor | 6am to 11pm = a@uni.edu; '
          'Snell = b@uni.edu';
      await syncDesks(session, desksFrom(raw), places: deskPlacesFrom(raw));
      await Desk.db.insertRow(session, Desk(name: 'Closed', active: false));

      // No sign-in needed.
      final desks = await endpoints.desks.list(sessionBuilder);
      expect(
        [for (final d in desks) (d.name, d.location, d.hours)],
        [
          ('Marino', 'Marino Center, 1st floor', '6am to 11pm'),
          ('Snell', null, null),
        ],
      );

      // Taking the hours out of the setting takes them off the desk.
      await syncDesks(session, desksFrom('Marino = a@uni.edu'));
      expect(
        (await endpoints.desks.list(sessionBuilder)).single.hours,
        isNull,
      );
    });
  });

  // Real transactions, as at sign-up: the default rollback runs every test
  // in one shared transaction, which hides this.
  withServerpod(
    'Desks at sign-up',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      const users = AuthUsers();

      test(
        'a new account is put at its desk inside its own transaction',
        () async {
          final session = sessionBuilder.build();
          final id = await session.db.transaction((transaction) async {
            final user = await users.create(session, transaction: transaction);
            await applyDeskList(
              session,
              accounts: {'New@uni.edu': user.id},
              desks: desksFrom('Curry Student Center desk = new@uni.edu'),
              transaction: transaction,
            );
            return user.id;
          });
          addTearDown(() async {
            await DeskStaff.db.deleteWhere(
              session,
              where: (t) => t.authUserId.equals(id),
            );
            await Desk.db.deleteWhere(
              session,
              where: (t) => t.name.equals('Curry Student Center desk'),
            );
            await users.delete(session, authUserId: id);
          });

          final link = await DeskStaff.db.findFirstRow(
            session,
            where: (t) => t.authUserId.equals(id),
          );
          expect(link, isNotNull);
        },
      );
    },
  );
}
