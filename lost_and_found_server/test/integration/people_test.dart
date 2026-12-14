import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/desks.dart';
import 'package:lost_and_found_server/src/services/people.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// The People & desks page: who can sign in, their role and their desk,
/// read-only, for staff only.
void main() {
  withServerpod('People & desks', (sessionBuilder, endpoints) {
    const users = AuthUsers();

    Future<UuidValue> account(
      Session session,
      String email, {
      String? name,
    }) async {
      final id = (await users.create(session)).id;
      await EmailAccount.db.insertRow(
        session,
        EmailAccount(authUserId: id, email: email, passwordHash: 'unused'),
      );
      if (name != null) {
        await UserProfile.db.insertRow(
          session,
          UserProfile(
            authUserId: id,
            name: name,
            city: '',
            state: '',
            country: '',
          ),
        );
      }
      return id;
    }

    test('lists each desk and every account with its role', () async {
      final session = sessionBuilder.build();
      await account(session, 'marino.desk@demo.test', name: 'Marino Desk');
      await account(session, 'alex@demo.test', name: 'Alex');
      await account(session, 'helper@demo.test');
      await syncDesks(
        session,
        {
          'Marino Center front desk': {'marino.desk@demo.test'},
        },
        places: {
          'Marino Center front desk': (
            location: 'Marino Center, ground floor',
            hours: '6am to 11pm',
          ),
        },
      );

      final people = await listPeople(
        session,
        admins: {'marino.desk@demo.test', 'helper@demo.test'},
      );

      expect(people.more, isFalse);
      expect(people.desks.map((d) => d.name), ['Marino Center front desk']);
      expect(people.desks.single.location, 'Marino Center, ground floor');
      final byEmail = {for (final p in people.accounts) p.email: p};
      expect(byEmail.keys, [
        'alex@demo.test',
        'helper@demo.test',
        'marino.desk@demo.test',
      ]);
      expect(byEmail['marino.desk@demo.test']!.staff, isTrue);
      expect(
        byEmail['marino.desk@demo.test']!.desk,
        'Marino Center front desk',
      );
      expect(byEmail['marino.desk@demo.test']!.name, 'Marino Desk');
      expect(byEmail['alex@demo.test']!.staff, isFalse);
      expect(byEmail['alex@demo.test']!.desk, isNull);
      // Staff with no desk yet, and no profile.
      expect(byEmail['helper@demo.test']!.staff, isTrue);
      expect(byEmail['helper@demo.test']!.desk, isNull);
      expect(byEmail['helper@demo.test']!.name, isNull);
    });

    test('a long list says there are more', () async {
      final session = sessionBuilder.build();
      await account(session, 'a@demo.test');
      await account(session, 'b@demo.test');
      final people = await listPeople(session, admins: {}, limit: 1);
      expect(people.accounts.map((p) => p.email), ['a@demo.test']);
      expect(people.more, isTrue);
    });

    test('a desk closed in the setting is not listed', () async {
      final session = sessionBuilder.build();
      await syncDesks(session, {
        'Snell Library desk': {},
      });
      await syncDesks(session, {
        'Curry Student Center desk': {},
      });
      final people = await listPeople(session, admins: {});
      expect(people.desks.map((d) => d.name), ['Curry Student Center desk']);
    });

    test('only signed-in staff can call it', () async {
      await expectLater(
        endpoints.admin.people(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.admin.people(
          sessionBuilder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              (await users.create(sessionBuilder.build())).id.toString(),
              {},
            ),
          ),
        ),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });
  });
}
