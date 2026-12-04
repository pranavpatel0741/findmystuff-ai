import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/app_dashboard_page.dart';
import 'package:lost_and_found_flutter/widgets/claim_tracker.dart';

import 'support/fakes.dart';

DeskInviteView _invite() => DeskInviteView(
  reportId: 8,
  item: ItemSummary(
    id: 22,
    type: ItemType.found,
    status: ItemStatus.active,
    category: 'Clothing',
    dateLostFound: DateTime(2026, 11, 18),
    heldAt: 'Snell Library desk',
  ),
  desk: DeskInfo(name: 'Snell Library desk', location: 'Snell, ground floor'),
  invitedAt: DateTime(2026, 11, 19),
);

/// A student's home: desks asking them in, their claims and reports, the
/// desks, and the way to every other page.
void main() {
  late FakeApi api;
  late FakeServer server;

  setUp(() async {
    server = await fakeServer();
    await server.signIn();
    api = useFakeApi();
  });

  Future<void> open(WidgetTester tester, {Size? size}) => showPage(
    tester,
    const AppDashboardPage(),
    size: size ?? const Size(1200, 2400),
    routes: {
      '/claim': (state) => Text(
        'questions of ${(state.extra as ChallengeView).claimId}',
      ),
    },
  );

  Future<void> press(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('with nothing yet, says what each part is for', (tester) async {
    await open(tester);
    expect(find.text('Lost something?'), findsOneWidget);
    expect(
      find.textContaining('When you claim an item, you’ll follow it here'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Report what you lost and we’ll keep checking'),
      findsOneWidget,
    );
    expect(find.text('How AI helps you find it'), findsOneWidget);
    expect(api.calls, containsAll(['myClaims()', 'myLossReports()']));
  });

  group('claims', () {
    testWidgets('ready for pickup first, three at most', (tester) async {
      api.claims = [
        claimView(1, category: 'Umbrella', status: ClaimStatus.rejected),
        claimView(2, category: 'Scarf'),
        claimView(3, category: 'Laptop', status: ClaimStatus.challenged),
        claimView(
          4,
          category: 'Wallet/Purse',
          status: ClaimStatus.released,
          pickupCode: 'K7P2QX',
          heldAt: 'Snell Library desk',
          collectBy: DateTime(2026, 12, 1),
        ),
      ];
      api.deskInfos = [
        DeskInfo(name: 'Snell Library desk', hours: '8am to 10pm'),
      ];
      await open(tester);

      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Wallet/Purse'), lessThan(top('Laptop')));
      expect(top('Laptop'), lessThan(top('Scarf')));
      // The fourth, a claim that went no further, waits under View all.
      expect(find.text('Umbrella'), findsNothing);
      // With where to collect it, and when the desk is open.
      final pickup = find.ancestor(
        of: find.text('K7P-2QX'),
        matching: find.byType(ClaimTracker),
      );
      expect(
        find.descendant(of: pickup, matching: find.text('Open 8am to 10pm')),
        findsOneWidget,
      );
    });

    testWidgets('one waiting for answers opens its questions', (tester) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.challenge = ChallengeView(
        claimId: 3,
        questions: ['What colour is it?'],
        unverifiable: false,
      );
      await open(tester);
      await press(tester, find.text('Answer the questions'));
      expect(api.calls, contains('myChallenge(3)'));
      expect(find.text('questions of 3'), findsOneWidget);
    });

    testWidgets('one that has ended says why and loads again', (tester) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.fails['myChallenge'] = ClaimRejected(reason: 'It was collected.');
      await open(tester);
      await press(tester, find.text('Answer the questions'));
      expect(find.text('It was collected.'), findsOneWidget);
      expect(api.calls.where((c) => c == 'myClaims()'), hasLength(2));
    });

    testWidgets('one that won’t open asks to try again', (tester) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.fails['myChallenge'] = Exception('down');
      await open(tester);
      await press(tester, find.text('Answer the questions'));
      expect(find.text('Couldn’t open the claim. Try again.'), findsOneWidget);
    });

    testWidgets('that won’t load say so', (tester) async {
      api.fails['myClaims'] = Exception('down');
      await open(tester);
      expect(find.text('Couldn’t load your claims.'), findsOneWidget);
    });

    testWidgets('View all opens My reports', (tester) async {
      await open(tester);
      await press(tester, find.text('View all').first);
      expect(find.text('at /my-reports'), findsOneWidget);
    });
  });

  group('a desk asking them in', () {
    testWidgets('claiming searches again, then opens the questions', (
      tester,
    ) async {
      api.invites = [_invite()];
      api.challenge = ChallengeView(
        claimId: 30,
        questions: ['What is on the label?'],
        unverifiable: false,
      );
      await open(tester);
      expect(
        find.text('Snell Library desk may have your item'),
        findsOneWidget,
      );

      await press(tester, find.text('Claim it'));
      expect(
        api.calls.where(
          (c) => c == 'searchAgain(8)' || c == 'openClaim(8, 22)',
        ),
        ['searchAgain(8)', 'openClaim(8, 22)'],
      );
      expect(find.text('questions of 30'), findsOneWidget);
    });

    testWidgets('a claim refused says why', (tester) async {
      api.invites = [_invite()];
      api.fails['openClaim'] = ClaimRejected(reason: 'Someone collected it.');
      await open(tester);
      await press(tester, find.text('Claim it'));
      expect(find.text('Someone collected it.'), findsOneWidget);
      expect(api.calls.where((c) => c == 'deskInvites()'), hasLength(2));
    });

    testWidgets('a claim that fails asks to try again', (tester) async {
      api.invites = [_invite()];
      api.fails['searchAgain'] = Exception('down');
      await open(tester);
      await press(tester, find.text('Claim it'));
      expect(find.text('Couldn’t start a claim. Try again.'), findsOneWidget);
      expect(api.called('openClaim'), isFalse);
    });

    testWidgets('their report opens from it', (tester) async {
      api.invites = [_invite()];
      await open(tester);
      await press(tester, find.text('See your report'));
      expect(find.text('at /reports/8'), findsOneWidget);
    });

    testWidgets('invites that won’t load show nothing', (tester) async {
      api.fails['deskInvites'] = Exception('down');
      await open(tester);
      expect(find.textContaining('may have your item'), findsNothing);
      expect(find.text('Lost something?'), findsOneWidget);
    });
  });

  group('reports', () {
    testWidgets('the three newest, and how each stands', (tester) async {
      api.lossReports = [
        lossReport(1, alertedAt: DateTime(2026, 11, 6)),
        lossReport(
          2,
          text: ' ',
          fields: [
            LossField(field: LossFieldType.category, value: 'Keys', sure: true),
          ],
          state: LossReportState.closed,
        ),
        lossReport(3, text: ''),
        lossReport(4, text: 'Fourth'),
      ];
      await open(tester);

      expect(
        find.text('Reported Nov 5, 2026 · new items may match: search again'),
        findsOneWidget,
      );
      expect(find.text('Keys'), findsOneWidget);
      expect(find.text('Reported Nov 5, 2026 · closed'), findsOneWidget);
      expect(find.text('Lost-item report'), findsOneWidget);
      expect(
        find.text('Reported Nov 5, 2026 · still watching'),
        findsOneWidget,
      );
      expect(find.text('Fourth'), findsNothing);

      await press(tester, find.text('Keys'));
      expect(find.text('at /my-reports'), findsOneWidget);
    });

    testWidgets('that won’t load say so', (tester) async {
      api.fails['myLossReports'] = Exception('down');
      await open(tester);
      expect(find.text('Couldn’t load your reports.'), findsOneWidget);
    });
  });

  group('desks', () {
    testWidgets('each desk is shown, and All desks lists them', (
      tester,
    ) async {
      api.deskInfos = [
        DeskInfo(name: 'Snell Library desk', location: 'Snell, ground floor'),
        DeskInfo(name: 'Curry Student Center desk'),
      ];
      await open(tester);
      expect(find.text('Snell, ground floor'), findsOneWidget);
      expect(find.text('Curry Student Center desk'), findsOneWidget);

      await press(tester, find.text('All desks'));
      expect(find.text('at /desks'), findsOneWidget);
    });

    testWidgets('that won’t load say so', (tester) async {
      api.fails['deskList'] = Exception('down');
      await open(tester);
      expect(find.text('Couldn’t load the desks.'), findsOneWidget);
    });
  });

  group('getting around', () {
    testWidgets('Report a lost item opens the report form', (
      tester,
    ) async {
      await open(tester);
      await press(tester, find.text('Report a lost item'));
      expect(find.text('at /report-lost'), findsOneWidget);
    });

    testWidgets('quick search opens the search', (tester) async {
      await open(tester);
      await press(tester, find.text('Quick search'));
      expect(find.text('at /search'), findsOneWidget);
    });

    for (final (label, path) in [
      ('Search', '/search'),
      ('Report Lost', '/report-lost'),
      ('My Reports', '/my-reports'),
      ('Dashboard', '/dashboard'),
    ]) {
      testWidgets('the side rail’s $label opens $path', (tester) async {
        await open(tester);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text('at $path'), findsOneWidget);
      });
    }

    testWidgets('a phone gets a bottom bar instead', (tester) async {
      // Just under a tablet: the test font's glyphs are a full em wide, too
      // wide for a narrower phone's headings.
      await open(tester, size: const Size(590, 1200));
      expect(find.byType(NavigationRail), findsNothing);
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('at /my-reports'), findsOneWidget);
    });

    testWidgets('the name goes to the landing page', (tester) async {
      await open(tester);
      await tester.tap(find.text('FindMyStuff AI'));
      await tester.pumpAndSettle();
      expect(find.text('at /'), findsOneWidget);
    });

    testWidgets('Profile opens the profile', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('at /profile'), findsOneWidget);
    });

    testWidgets('signing out ends the session', (tester) async {
      server.answers['serverpod_auth_core.status.signOutDevice'] = (_) => null;
      await open(tester);
      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();
      expect(server.callsTo('serverpod_auth_core.status.signOutDevice'), [
        isEmpty,
      ]);
      expect(server.isSignedIn, isFalse);
      expect(find.text('at /'), findsOneWidget);
    });
  });
}
