import 'package:lost_and_found_server/src/services/admins.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  test('the admin list is read from a comma or space separated value', () {
    expect(
      adminEmailsFrom(' Staff@Uni.edu, desk@uni.edu  lead@uni.edu,'),
      {'staff@uni.edu', 'desk@uni.edu', 'lead@uni.edu'},
    );
    expect(adminEmailsFrom(null), isEmpty);
  });

  withServerpod('Admin list', (sessionBuilder, endpoints) {
    const users = AuthUsers();

    Future<Set<String>> scopesOf(Session s, UuidValue id) async =>
        (await users.get(s, authUserId: id)).scopeNames;

    test('listed emails get the admin scope; others lose it', () async {
      final session = sessionBuilder.build();
      final staff = (await users.create(session)).id;
      final former = (await users.create(session, scopes: {Scope.admin})).id;
      final student = (await users.create(session)).id;

      final signedOut = <UuidValue>[];
      await applyAdminList(
        session,
        accounts: {
          'Staff@uni.edu': staff,
          'former@uni.edu': former,
          'student@uni.edu': student,
        },
        adminEmails: {'staff@uni.edu'},
        signOut: (session, id, transaction) async => signedOut.add(id),
      );
      expect(
        signedOut,
        [former],
        reason: 'removed staff lose access at once, not at their next sign-in',
      );

      expect(await scopesOf(session, staff), contains(Scope.admin.name));
      expect(
        await scopesOf(session, former),
        isNot(contains(Scope.admin.name)),
      );
      expect(await scopesOf(session, student), isEmpty);
    });
  });

  // Real transactions, as at sign-up: the default rollback runs every test
  // in one shared transaction, which hides this.
  withServerpod(
    'Admin list at sign-up',
    rollbackDatabase: RollbackDatabase.disabled,
    (
      sessionBuilder,
      endpoints,
    ) {
      const users = AuthUsers();

      test('sees the account its own transaction just created', () async {
        final session = sessionBuilder.build();
        final id = await session.db.transaction((transaction) async {
          final user = await users.create(session, transaction: transaction);
          await applyAdminList(
            session,
            accounts: {'staff@uni.edu': user.id},
            adminEmails: {'staff@uni.edu'},
            transaction: transaction,
          );
          return user.id;
        });
        addTearDown(() => users.delete(session, authUserId: id));

        expect(
          (await users.get(session, authUserId: id)).scopeNames,
          contains(Scope.admin.name),
        );
      });
    },
  );
}
