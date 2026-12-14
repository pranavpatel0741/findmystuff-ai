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

  test('a ready-made account is named from its address', () {
    expect(demoNameFrom('marino.desk@findmystuff.test'), 'Marino Desk');
    expect(demoNameFrom('alex@findmystuff.test'), 'Alex');
    expect(demoNameFrom('mary-jo_smith+demo@x.test'), 'Mary Jo Smith Demo');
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

    Future<void> setPassword(
      Session session, {
      required String email,
      required String password,
    }) async {
      final account = (await EmailAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals(email),
      ))!;
      await EmailAccount.db.updateRow(
        session,
        account.copyWith(passwordHash: 'test:$password'),
      );
    }

    Future<String?> hashOf(Session session, String email) async =>
        (await EmailAccount.db.findFirstRow(
          session,
          where: (t) => t.email.equals(email),
        ))?.passwordHash;

    test('missing accounts are made once', () async {
      final session = sessionBuilder.build();
      expect(
        await syncDemoAccounts(
          session,
          {'desk.demo@demo.test': 'A-long-Passw0rd!'},
          addSignIn: record,
          setPassword: setPassword,
        ),
        ['desk.demo@demo.test'],
      );
      // Every start-up runs it again: only the new account is made.
      expect(
        await syncDemoAccounts(
          session,
          {
            'desk.demo@demo.test': 'A-long-Passw0rd!',
            'second@demo.test': 'Second-Passw0rd!',
          },
          addSignIn: record,
          setPassword: setPassword,
        ),
        ['second@demo.test'],
      );
      expect(
        await EmailAccount.db.count(
          session,
          where: (t) => t.email.equals('desk.demo@demo.test'),
        ),
        1,
      );
    });

    test('a new password in the setting replaces the old one', () async {
      final session = sessionBuilder.build();
      await syncDemoAccounts(
        session,
        {'desk.demo@demo.test': 'A-long-Passw0rd!'},
        addSignIn: record,
        setPassword: setPassword,
      );
      await syncDemoAccounts(
        session,
        {'desk.demo@demo.test': 'Another-Passw0rd!'},
        addSignIn: record,
        setPassword: setPassword,
      );
      expect(
        await hashOf(session, 'desk.demo@demo.test'),
        'test:Another-Passw0rd!',
      );
    });

    test('an account not in the setting is left alone', () async {
      final session = sessionBuilder.build();
      await syncDemoAccounts(
        session,
        {'someone@demo.test': 'Their-Own-Passw0rd!'},
        addSignIn: record,
        setPassword: setPassword,
      );
      await syncDemoAccounts(
        session,
        {'desk.demo@demo.test': 'A-long-Passw0rd!'},
        addSignIn: record,
        setPassword: setPassword,
      );
      expect(
        await hashOf(session, 'someone@demo.test'),
        'test:Their-Own-Passw0rd!',
      );
    });

    test('each ready-made account opens with a profile for its role', () async {
      final session = sessionBuilder.build();
      await syncDemoAccounts(
        session,
        {
          'marino.desk@demo.test': 'A-long-Passw0rd!',
          'alex@demo.test': 'Second-Passw0rd!',
        },
        addSignIn: record,
        setPassword: setPassword,
      );
      const desks = {
        'Marino Center front desk': {'marino.desk@demo.test'},
      };
      const places = {
        'Marino Center front desk': (
          location: 'Marino Center, ground floor',
          hours: '6am to 11pm',
        ),
      };
      expect(
        await syncDemoProfiles(
          session,
          ['marino.desk@demo.test', 'alex@demo.test', 'nobody@demo.test'],
          desks: desks,
          places: places,
        ),
        unorderedEquals(['marino.desk@demo.test', 'alex@demo.test']),
      );
      Future<UserProfile?> profileOf(String email) async {
        final account = (await EmailAccount.db.findFirstRow(
          session,
          where: (t) => t.email.equals(email),
        ))!;
        return UserProfile.db.findFirstRow(
          session,
          where: (t) => t.authUserId.equals(account.authUserId),
        );
      }

      final desk = (await profileOf('marino.desk@demo.test'))!;
      expect(desk.name, 'Marino Desk');
      expect(desk.fullAddress, 'Marino Center, ground floor');
      final student = (await profileOf('alex@demo.test'))!;
      expect(student.name, 'Alex');
      expect(student.fullAddress, isNull);

      // Every start-up runs it again: nothing more is made.
      expect(
        await syncDemoProfiles(
          session,
          ['marino.desk@demo.test', 'alex@demo.test'],
          desks: desks,
          places: places,
        ),
        isEmpty,
      );
    });

    test('a profile its person made or edited is never changed', () async {
      final session = sessionBuilder.build();
      await syncDemoAccounts(
        session,
        {'alex@demo.test': 'Second-Passw0rd!'},
        addSignIn: record,
        setPassword: setPassword,
      );
      final account = (await EmailAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals('alex@demo.test'),
      ))!;
      await UserProfile.db.insertRow(
        session,
        UserProfile(
          authUserId: account.authUserId,
          name: 'Alex Rivera',
          city: 'Boston',
          state: 'MA',
          country: 'USA',
        ),
      );
      expect(await syncDemoProfiles(session, ['alex@demo.test']), isEmpty);
      final profile = await UserProfile.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(account.authUserId),
      );
      expect(profile!.name, 'Alex Rivera');
      expect(profile.city, 'Boston');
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
