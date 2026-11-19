import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/demo_accounts.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  test('the setting lists email and password pairs', () {
    expect(
      demoAccountsFrom(
        ' Alex@Demo.test  s3cret-One!; sam@demo.test pw2\n'
        'not-an-email x;  ;priya@demo.test',
      ),
      {'alex@demo.test': 's3cret-One!', 'sam@demo.test': 'pw2'},
    );
    expect(demoAccountsFrom(null), isEmpty);
  });

  withServerpod('Demo accounts', (sessionBuilder, endpoints) {
    // The real sign-in needs the server's auth services, which tests don't
    // start; this one records what it was given.
    Future<void> record(
      Session session, {
      required UuidValue authUserId,
      required String email,
      required String password,
      required Transaction transaction,
    }) async {
      await EmailAccount.db.insertRow(
        session,
        EmailAccount(
          authUserId: authUserId,
          email: email,
          passwordHash: 'test:$password',
        ),
        transaction: transaction,
      );
    }

    test('missing accounts are made once', () async {
      final session = sessionBuilder.build();
      expect(
        await syncDemoAccounts(session, {
          'desk.demo@demo.test': 'A-long-Passw0rd!',
        }, addSignIn: record),
        ['desk.demo@demo.test'],
      );
      // Every start-up runs it again: nothing changes, password included.
      expect(
        await syncDemoAccounts(session, {
          'desk.demo@demo.test': 'Another-Passw0rd!',
          'second@demo.test': 'Second-Passw0rd!',
        }, addSignIn: record),
        ['second@demo.test'],
      );
      final account = await EmailAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals('desk.demo@demo.test'),
      );
      expect(account!.passwordHash, 'test:A-long-Passw0rd!');
      expect(
        await EmailAccount.db.count(
          session,
          where: (t) => t.email.equals('desk.demo@demo.test'),
        ),
        1,
      );
    });

    test('with sign-up closed, nobody signs up or resets a password', () async {
      final real = signUpOpen;
      signUpOpen = (_) => false;
      addTearDown(() => signUpOpen = real);
      await expectLater(
        endpoints.emailIdp.startRegistration(
          sessionBuilder,
          email: 'new@demo.test',
        ),
        throwsA(isA<SignUpClosed>()),
      );
      await expectLater(
        endpoints.emailIdp.startPasswordReset(
          sessionBuilder,
          email: 'new@demo.test',
        ),
        throwsA(isA<SignUpClosed>()),
      );
    });
  });
}
