import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';

import 'support/fakes.dart';

ClaimQueueEntry _entry(
  int id,
  ClaimStatus status, {
  int day = 10,
  DateTime? collectBy,
  DateTime? collectedAt,
}) => ClaimQueueEntry(
  claimId: id,
  itemId: id + 10,
  category: 'Keys',
  status: status,
  openedAt: DateTime(2026, 11, day),
  claimant: 'Ada Lovelace',
  collectBy: collectBy,
  collectedAt: collectedAt,
);

/// The staff console: Today's counts, the claims, reports and items tabs,
/// handing over at the counter, and the assistants.
void main() {
  late FakeApi api;
  late FakeServer server;

  setUp(() async {
    server = await fakeServer();
    await server.signIn();
  });

  Future<void> open(WidgetTester tester, {Size? size}) async {
    await showPage(
      tester,
      const AdminClaimsPage(),
      size: size ?? const Size(1200, 2400),
    );
  }

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.widgetWithText(Tab, name));
    await tester.pumpAndSettle();
  }

  group('Today', () {
    setUp(() => api = useFakeApi());

    testWidgets('shows the desk’s name and what needs doing', (tester) async {
      api.overview = overviewOf(
        detailsToCheck: 2,
        claimsInReview: 1,
        claimsNotVerified: 2,
        readyForPickup: 4,
        pickupOverdue: 1,
        claimsChallenged: 5,
      );
      await open(tester);

      expect(find.text('Snell Library desk'), findsOneWidget);
      expect(find.text('Today at your desk'), findsOneWidget);
      // In review and not verified both wait for a decision.
      final waiting = find.ancestor(
        of: find.text('Claims waiting for you'),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: waiting, matching: find.text('3')),
        findsOneWidget,
      );
      expect(find.text('1 past the collect-by date'), findsOneWidget);
      expect(find.text('Released, all time'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('a count opens its tab, showing just those', (tester) async {
      api.overview = overviewOf(readyForPickup: 1);
      api.queue = [
        _entry(1, ClaimStatus.inReview),
        _entry(2, ClaimStatus.released, collectBy: DateTime(2099, 1, 1)),
      ];
      await open(tester);

      await tester.tap(find.text('Ready for pickup').first);
      await tester.pumpAndSettle();
      expect(api.called('claimQueue'), isTrue);
      expect(find.text('Keys · item #12 · claim #2'), findsOneWidget);
      expect(find.text('Keys · item #11 · claim #1'), findsNothing);
      final pickup = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Ready for pickup (1)'),
      );
      expect(pickup.selected, isTrue);
    });

    testWidgets('the loss reports line opens the Reports tab', (tester) async {
      api.reports = [reportView(5)];
      await open(tester);

      await tester.tap(find.text('Loss reports matched to your items'));
      await tester.pumpAndSettle();
      expect(api.called('openReports'), isTrue);
      expect(find.text('Black leather wallet with a red stitch'), findsOne);
    });

    testWidgets('exporting shows what is in it and copies the CSV', (
      tester,
    ) async {
      final copied = watchClipboard(tester);
      await open(tester);

      await tester.tap(find.text('Export items'));
      await tester.pumpAndSettle();
      expect(find.text('Items export'), findsOneWidget);
      expect(find.textContaining('no vision detail, no photos'), findsOne);

      await tester.tap(find.text('Copy CSV'));
      await tester.pumpAndSettle();
      expect(copied, ['id,category\n1,Umbrella']);
      expect(find.text('Items export'), findsNothing);
    });

    testWidgets('a failed export says so', (tester) async {
      api.fails['exportItemsCsv'] = Exception('down');
      await open(tester);
      await tester.tap(find.text('Export items'));
      await tester.pumpAndSettle();
      expect(find.text('Export failed'), findsOneWidget);
    });

    testWidgets('running retention says what went, and counts again', (
      tester,
    ) async {
      await open(tester);
      expect(api.calls.where((c) => c == 'adminOverview()'), hasLength(1));

      await tester.tap(find.text('Run retention now'));
      await tester.pump();
      expect(find.text('Purged 3 items and 2 reports'), findsOneWidget);
      expect(api.calls.where((c) => c == 'adminOverview()'), hasLength(2));
    });

    testWidgets('a failed retention run says so', (tester) async {
      api.fails['runRetention'] = Exception('down');
      await open(tester);
      await tester.tap(find.text('Run retention now'));
      await tester.pumpAndSettle();
      expect(find.text('Retention run failed'), findsOneWidget);
    });

    testWidgets('only staff see the counts', (tester) async {
      api.fails['adminOverview'] = Exception('not staff');
      api.fails['desks'] = Exception('not staff');
      await open(tester);
      expect(find.text('Only staff can see this.'), findsOneWidget);
      // Without a desk the bar says what the page is.
      expect(find.text('Lost and found'), findsOneWidget);
    });
  });

  group('handing over with a pickup code', () {
    setUp(() => api = useFakeApi());

    Future<void> find0(WidgetTester tester, String code) async {
      await tester.enterText(
        find.widgetWithText(TextField, 'Pickup code'),
        code,
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Find'));
      await tester.pumpAndSettle();
    }

    testWidgets('finds the item, then hands it over', (tester) async {
      api.pickups['K7P2QX'] = PickupView(
        claimId: 3,
        itemId: 14,
        category: 'Keys',
        claimant: 'Ada Lovelace',
        heldAt: 'Snell Library desk',
        collectBy: DateTime(2020, 1, 2),
      );
      await open(tester);
      await find0(tester, ' K7P2QX ');

      expect(api.calls, contains('pickup(K7P2QX)'));
      expect(find.text('Keys · item #14'), findsOneWidget);
      expect(find.textContaining('Claimed by Ada Lovelace'), findsOneWidget);
      expect(find.textContaining('Jan 2, 2020 (overdue)'), findsOneWidget);

      await tester.tap(find.text('Hand over'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('handOver(K7P2QX)'));
      expect(find.text('Handed over: Keys, item #14.'), findsOneWidget);
      expect(find.text('Keys · item #14'), findsNothing);
      // Today counts again after a hand-over.
      expect(api.calls.where((c) => c == 'adminOverview()'), hasLength(2));
    });

    testWidgets('an unknown code finds nothing', (tester) async {
      await open(tester);
      await find0(tester, 'ZZZ999');
      expect(find.text('No item is waiting for that code.'), findsOneWidget);
      expect(find.text('Hand over'), findsNothing);
    });

    testWidgets('an empty code asks the server nothing', (tester) async {
      await open(tester);
      await find0(tester, '   ');
      expect(api.called('pickup'), isFalse);
    });

    testWidgets('the server’s reason is shown when it refuses', (
      tester,
    ) async {
      api.fails['pickup'] = ClaimRejected(reason: 'That code has expired.');
      await open(tester);
      await find0(tester, 'K7P2QX');
      expect(find.text('That code has expired.'), findsOneWidget);
    });

    testWidgets('anything else asks to try again', (tester) async {
      api.fails['pickup'] = Exception('down');
      await open(tester);
      await find0(tester, 'K7P2QX');
      expect(find.text('That didn’t work. Try again.'), findsOneWidget);
    });
  });

  group('Claims', () {
    setUp(() => api = useFakeApi());

    testWidgets('to do first: decisions, then failed, then unanswered', (
      tester,
    ) async {
      api.queue = [
        _entry(1, ClaimStatus.challenged, day: 12),
        _entry(2, ClaimStatus.inReview, day: 3),
        _entry(3, ClaimStatus.notVerified, day: 4),
        _entry(4, ClaimStatus.inReview, day: 9),
        _entry(5, ClaimStatus.rejected),
      ];
      await open(tester);
      await tab(tester, 'Claims');

      expect(find.text('To do (4)'), findsOneWidget);
      final titles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title as Text).data)
          .toList();
      expect(titles, [
        'Keys · item #14 · claim #4',
        'Keys · item #12 · claim #2',
        'Keys · item #13 · claim #3',
        'Keys · item #11 · claim #1',
      ]);
      expect(
        find.text('Needs a decision · Ada Lovelace · opened Nov 9, 2026'),
        findsOneWidget,
      );
      expect(find.textContaining('Challenge not passed'), findsOneWidget);
    });

    testWidgets('done and all show the rest', (tester) async {
      api.queue = [
        _entry(1, ClaimStatus.inReview),
        _entry(
          2,
          ClaimStatus.released,
          collectBy: DateTime(2026, 11, 20),
          collectedAt: DateTime(2026, 11, 15),
        ),
        _entry(3, ClaimStatus.rejected),
        // Released before pickup codes: done.
        _entry(4, ClaimStatus.released),
      ];
      await open(tester);
      await tab(tester, 'Claims');

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Collected Nov 15, 2026'), findsOneWidget);
      expect(find.textContaining('Rejected · Ada'), findsOneWidget);
      expect(find.textContaining('Released · Ada'), findsOneWidget);
      expect(find.text('Keys · item #11 · claim #1'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(4));
    });

    testWidgets('an empty list says there is nothing to do', (tester) async {
      await open(tester);
      await tab(tester, 'Claims');
      expect(find.text('Nothing waiting for this desk.'), findsOneWidget);

      await tester.tap(find.textContaining('Ready for pickup ('));
      await tester.pumpAndSettle();
      expect(find.text('Nothing waiting to be collected.'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('No claims here.'), findsOneWidget);
    });

    testWidgets('only staff can review claims', (tester) async {
      api.fails['claimQueue'] = Exception('not staff');
      await open(tester);
      await tab(tester, 'Claims');
      expect(find.text('Only staff can review claims.'), findsOneWidget);
    });

    testWidgets('a claim opens its evidence, and the list loads again after', (
      tester,
    ) async {
      api.queue = [_entry(7, ClaimStatus.inReview)];
      api.fails['evidencePacket'] = Exception('gone');
      await open(tester);
      await tab(tester, 'Claims');

      await tester.tap(find.text('Keys · item #17 · claim #7'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('evidencePacket(7)'));
      expect(find.text('Claim #7'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(api.calls.where((c) => c == 'claimQueue()'), hasLength(2));
    });
  });

  group('Reports', () {
    setUp(() => api = useFakeApi());

    testWidgets('each says who filed it and how many items it was shown', (
      tester,
    ) async {
      api.reports = [
        reportView(5, alerted: true),
        reportView(6, text: 'Grey scarf', shown: 1),
      ];
      await open(tester);
      await tab(tester, 'Reports');

      expect(
        find.text(
          'Filed Nov 3, 2026 by Ada Lovelace · shown 2 items · '
          'new possible matches',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Filed Nov 3, 2026 by Ada Lovelace · shown 1 item'),
        findsOneWidget,
      );
    });

    testWidgets('a report opens with its matches', (tester) async {
      api.reports = [reportView(5)];
      api.fails['reportMatches'] = Exception('gone');
      await open(tester);
      await tab(tester, 'Reports');
      await tester.tap(find.text('Black leather wallet with a red stitch'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('reportMatches(5)'));
      expect(find.text('Report #5'), findsOneWidget);
      expect(find.text('Couldn’t load this report.'), findsOneWidget);
    });

    testWidgets('none open says so', (tester) async {
      await open(tester);
      await tab(tester, 'Reports');
      expect(
        find.text('No open loss reports matched to your items'),
        findsOneWidget,
      );
    });

    testWidgets('a failed load says so', (tester) async {
      api.fails['openReports'] = Exception('down');
      await open(tester);
      await tab(tester, 'Reports');
      expect(find.text('Couldn’t load reports.'), findsOneWidget);
    });
  });

  group('Items', () {
    setUp(() => api = useFakeApi());

    testWidgets('start with the ones not listed yet', (tester) async {
      api.inventory = [adminItem(31, category: 'Umbrella')];
      await open(tester);
      await tab(tester, 'Items');
      expect(api.calls, contains('adminItems(received)'));
      expect(find.text('Umbrella · #31'), findsOneWidget);
    });
  });

  group('Assistants', () {
    setUp(() => api = useFakeApi());

    testWidgets('lists the staff assistants only', (tester) async {
      api.tokens = [
        agentToken('Claude Desktop'),
        agentToken('Campus agent', kind: AgentKind.search),
      ];
      await open(tester);
      await tab(tester, 'Assistants');

      expect(find.text('AI assistant for staff'), findsOneWidget);
      expect(find.text('Claude Desktop'), findsOneWidget);
      expect(find.text('Campus agent'), findsNothing);
      expect(
        find.text('Last used 2026-11-20 · expires 2026-11-27'),
        findsOneWidget,
      );
    });

    testWidgets('connecting one shows its token once, to copy', (
      tester,
    ) async {
      final copied = watchClipboard(tester);
      await open(tester);
      await tab(tester, 'Assistants');
      expect(find.text('No assistants connected.'), findsOneWidget);

      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Desk laptop',
      );
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30 days').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(api.calls, contains('createAgentToken(staff, Desk laptop, 30)'));
      expect(find.text('Copy it now'), findsOneWidget);
      expect(find.text('fms_test_0123456789'), findsOneWidget);
      expect(find.textContaining('FINDMYSTUFF_TOKEN'), findsOneWidget);

      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, ['fms_test_0123456789']);
      expect(find.text('Copied'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Copy it now'), findsNothing);
      expect(find.text('Desk laptop'), findsOneWidget);
    });

    testWidgets('cancelling creates nothing', (tester) async {
      await open(tester);
      await tab(tester, 'Assistants');
      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.called('createAgentToken'), isFalse);
    });

    testWidgets('a refusal gives the server’s reason', (tester) async {
      api.fails['createAgentToken'] = AgentNotAllowed(
        reason: 'Five assistants at most.',
      );
      await open(tester);
      await tab(tester, 'Assistants');
      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Five assistants at most.'), findsOneWidget);
    });

    testWidgets('revoking asks first, then removes it', (tester) async {
      api.tokens = [agentToken('Claude Desktop')];
      await open(tester);
      await tab(tester, 'Assistants');

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      expect(find.text('Revoke “Claude Desktop”?'), findsOneWidget);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(api.called('revokeAgentToken'), isFalse);

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();
      expect(
        api.calls,
        contains('revokeAgentToken(${agentToken('Claude Desktop').id})'),
      );
      expect(find.text('No assistants connected.'), findsOneWidget);
    });

    testWidgets('a failed revoke says so', (tester) async {
      api.tokens = [agentToken('Claude Desktop')];
      api.fails['revokeAgentToken'] = Exception('down');
      await open(tester);
      await tab(tester, 'Assistants');
      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t revoke it. Try again.'), findsOneWidget);
    });
  });

  group('the bar', () {
    setUp(() => api = useFakeApi());

    testWidgets('signing out ends the session and goes to the landing page', (
      tester,
    ) async {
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

    testWidgets('Profile opens the profile', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('at /profile'), findsOneWidget);
    });

    testWidgets('the wide button logs a found item', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('Log a found item'));
      await tester.pumpAndSettle();
      expect(find.text('at /report-found'), findsOneWidget);
    });

    testWidgets('on a phone the tabs scroll and the button is a camera', (
      tester,
    ) async {
      await open(tester, size: const Size(390, 844));
      expect(tester.widget<TabBar>(find.byType(TabBar)).isScrollable, isTrue);
      expect(find.text('Log a found item'), findsNothing);
      await tester.tap(find.byTooltip('Log a found item'));
      await tester.pumpAndSettle();
      expect(find.text('at /report-found'), findsOneWidget);
    });
  });
}
