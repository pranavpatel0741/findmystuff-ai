import 'dart:async';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:lost_and_found_server/src/services/notices.dart';
import 'package:lost_and_found_server/src/services/notify.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _student = '30000000-0000-4000-8000-000000000001';
const _other = '30000000-0000-4000-8000-000000000002';
const _marinoStaff = '30000000-0000-4000-8000-000000000003';
const _snellStaff = '30000000-0000-4000-8000-000000000004';

void main() {
  withServerpod('Inbox', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            {...scopes, AgentAccess.person},
          ),
        );
    Session server() => sessionBuilder.build();
    UuidValue id(String user) => UuidValue.fromString(user);

    Future<void> tell(String user, String title, {String? dedupeKey}) => notify(
      server(),
      id(user),
      kind: NoticeKind.claimApproved,
      title: title,
      body: 'Open the app to see it.',
      claimId: 7,
      dedupeKey: dedupeKey,
    );

    test('each person sees only their own notices', () async {
      await tell(_student, 'Yours');
      await tell(_other, 'Theirs');
      final mine = await endpoints.notices.mine(as(_student));
      expect([for (final n in mine) n.title], ['Yours']);
      expect(await endpoints.notices.unreadCount(as(_student)), 1);
    });

    test('marking read touches only your own', () async {
      await tell(_student, 'Yours');
      await tell(_other, 'Theirs');
      final theirs = (await endpoints.notices.mine(as(_other))).single;
      final yours = (await endpoints.notices.mine(as(_student))).single;

      await endpoints.notices.markRead(as(_student), [theirs.id, yours.id]);
      expect(await endpoints.notices.unreadCount(as(_student)), 0);
      expect(await endpoints.notices.unreadCount(as(_other)), 1);
      expect((await endpoints.notices.mine(as(_student))).single.read, isTrue);

      await endpoints.notices.markAllRead(as(_student));
      expect(await endpoints.notices.unreadCount(as(_other)), 1);
    });

    test('an agent token cannot read an inbox', () async {
      final agent = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(_student, {
          AgentAccess.search,
        }),
      );
      await expectLater(
        endpoints.notices.mine(agent),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
      await expectLater(
        endpoints.notices.watch(agent).first,
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('one event makes one notice per person', () async {
      await tell(_student, 'Approved', dedupeKey: 'claim:7');
      await tell(_student, 'Approved', dedupeKey: 'claim:7');
      await tell(_other, 'Approved', dedupeKey: 'claim:7');
      expect(await endpoints.notices.mine(as(_student)), hasLength(1));
      expect(await endpoints.notices.mine(as(_other)), hasLength(1));
    });

    test('a desk notice reaches that desk’s staff only', () async {
      final marinoDesk = await joinDesk(server(), _marinoStaff);
      await joinDesk(server(), _snellStaff, snell);
      await tellDesk(
        server(),
        marinoDesk,
        kind: NoticeKind.claimOpened,
        title: 'New claim on item #3',
        body: 'A student claimed item #3.',
        itemId: 3,
      );
      expect(
        (await endpoints.notices.mine(as(_marinoStaff))).single.itemId,
        3,
      );
      expect(await endpoints.notices.mine(as(_snellStaff)), isEmpty);
      expect(await endpoints.notices.mine(as(_student)), isEmpty);
    });

    test('a new notice reaches the open app as it happens', () async {
      final got = <NoticeView>[];
      final others = <NoticeView>[];
      final sub = endpoints.notices.watch(as(_student)).listen(got.add);
      final otherSub = endpoints.notices.watch(as(_other)).listen(others.add);
      // Redis takes a moment to subscribe.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      await tell(_student, 'Approved');
      for (var i = 0; i < 50 && got.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect([for (final n in got) n.title], ['Approved']);
      expect(others, isEmpty);
      await sub.cancel();
      await otherSub.cancel();
    });

    test(
      'a student hears of each event in their inbox, not by email',
      () async {
        final mailed = <String>[];
        final realMail = sendMail;
        sendMail =
            (session, {required to, required subject, required text}) async =>
                mailed.add(subject);
        addTearDown(() => sendMail = realMail);

        await tellStudent(
          server(),
          id(_student),
          kind: NoticeKind.newMatch,
          subject: 'Something that might be yours was handed in',
          text: 'Open the app and search again.',
          reportId: 4,
        );
        final notice = (await endpoints.notices.mine(as(_student))).single;
        expect(notice.kind, NoticeKind.newMatch);
        expect(notice.reportId, 4);
        // A new-match notice never says which item.
        expect(notice.itemId, isNull);
        // Email is off unless the server says otherwise.
        expect(mailed, isEmpty);
      },
    );
  });
}
