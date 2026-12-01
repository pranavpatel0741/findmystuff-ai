import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/my_reports_page.dart';

import 'support/fakes.dart';

/// My reports: a student's loss reports, searched again or closed, and
/// their claims, picked up where they were left.
void main() {
  late FakeApi api;

  setUp(() async {
    await fakeServer();
    api = useFakeApi();
  });

  Future<void> open(WidgetTester tester) => showPage(
    tester,
    const MyReportsPage(),
    size: const Size(900, 1600),
    routes: {
      '/results': (state) => Text(
        'results of ${(state.extra as LossReportResult).reportId}',
      ),
      '/claim': (state) => Text(
        'questions of ${(state.extra as ChallengeView).claimId}',
      ),
    },
  );

  Future<void> claimsTab(WidgetTester tester) async {
    await tester.tap(find.text('Claims'));
    await tester.pumpAndSettle();
  }

  group('lost items', () {
    testWidgets('each report says when and how it stands', (tester) async {
      api.lossReports = [
        lossReport(1, alertedAt: DateTime(2026, 11, 6)),
        lossReport(
          2,
          text: '',
          fields: [
            LossField(field: LossFieldType.category, value: 'Keys', sure: true),
            LossField(field: LossFieldType.colour, value: 'silver', sure: true),
          ],
          state: LossReportState.closed,
        ),
        lossReport(3, text: ''),
      ];
      await open(tester);

      expect(find.text('Blue umbrella with a wooden handle'), findsOneWidget);
      expect(
        find.text('Reported Nov 5, 2026 · New items may match'),
        findsOneWidget,
      );
      // Only details: they stand in for the words.
      expect(find.text('Keys, silver'), findsOneWidget);
      expect(find.text('Reported Nov 5, 2026 · closed'), findsOneWidget);
      // Neither: it was a photo search.
      expect(find.text('Photo search'), findsOneWidget);
    });

    testWidgets('searching again shows the new results', (tester) async {
      api.lossReports = [lossReport(4)];
      api.again = LossReportResult(reportId: 4, items: []);
      await open(tester);

      await tester.tap(find.text('Search again'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('searchAgain(4)'));
      expect(find.text('results of 4'), findsOneWidget);
    });

    testWidgets('a search that fails says so', (tester) async {
      api.lossReports = [lossReport(4)];
      api.fails['searchAgain'] = Exception('down');
      await open(tester);
      await tester.tap(find.text('Search again'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t search. Try again.'), findsOneWidget);
    });

    testWidgets('a long press closes one, after asking', (tester) async {
      api.lossReports = [lossReport(4)];
      await open(tester);

      await tester.longPress(find.text('Blue umbrella with a wooden handle'));
      await tester.pumpAndSettle();
      expect(find.text('Close this report?'), findsOneWidget);
      await tester.tap(find.text('Keep it open'));
      await tester.pumpAndSettle();
      expect(api.called('closeLossReport'), isFalse);

      await tester.longPress(find.text('Blue umbrella with a wooden handle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close it'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('closeLossReport(4)'));
      // Loaded again, to show it closed.
      expect(api.calls.where((c) => c == 'myLossReports()'), hasLength(2));
    });

    testWidgets('a close that fails says so', (tester) async {
      api.lossReports = [lossReport(4)];
      api.fails['closeLossReport'] = Exception('down');
      await open(tester);
      await tester.longPress(find.text('Blue umbrella with a wooden handle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close it'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t close it. Try again.'), findsOneWidget);
    });

    testWidgets('a closed report can’t be closed again', (tester) async {
      api.lossReports = [lossReport(4, state: LossReportState.closed)];
      await open(tester);
      await tester.longPress(find.text('Blue umbrella with a wooden handle'));
      await tester.pumpAndSettle();
      expect(find.text('Close this report?'), findsNothing);
    });

    testWidgets('none yet offers to report one', (tester) async {
      await open(tester);
      expect(find.text('No lost items reported'), findsOneWidget);
      await tester.tap(find.text('Report Lost Item'));
      await tester.pumpAndSettle();
      expect(find.text('at /report-lost'), findsOneWidget);
    });

    testWidgets('reports that won’t load say so', (tester) async {
      api.fails['myLossReports'] = Exception('down');
      await open(tester);
      expect(find.text('Couldn’t load your reports.'), findsOneWidget);
    });
  });

  group('claims', () {
    testWidgets('each shows where it stands and its desk', (tester) async {
      api.claims = [
        claimView(
          1,
          status: ClaimStatus.released,
          heldAt: 'Snell Library desk',
          pickupCode: 'K7P2QX',
          collectBy: DateTime(2026, 12, 1),
        ),
        claimView(2, category: 'Umbrella'),
      ];
      api.deskInfos = [
        DeskInfo(
          name: 'Snell Library desk',
          location: 'Snell Library, ground floor',
          hours: '8am to 10pm',
        ),
      ];
      await open(tester);
      await claimsTab(tester);

      expect(find.text('Keys'), findsOneWidget);
      expect(find.text('K7P-2QX'), findsOneWidget);
      expect(find.textContaining('Snell Library, ground floor'), findsOne);
      expect(find.text('Umbrella'), findsOneWidget);
      expect(find.text('Staff checking'), findsOneWidget);
    });

    testWidgets('one still unanswered opens its questions', (tester) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.challenge = ChallengeView(
        claimId: 3,
        questions: ['What colour is it?'],
        unverifiable: false,
      );
      await open(tester);
      await claimsTab(tester);

      await tester.tap(find.text('Answer the questions'));
      await tester.pumpAndSettle();
      expect(api.calls, contains('myChallenge(3)'));
      expect(find.text('questions of 3'), findsOneWidget);
    });

    testWidgets('one that has ended says why, and the list loads again', (
      tester,
    ) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.fails['myChallenge'] = ClaimRejected(
        reason: 'This item was handed over.',
      );
      await open(tester);
      await claimsTab(tester);

      await tester.tap(find.text('Answer the questions'));
      await tester.pumpAndSettle();
      expect(find.text('This item was handed over.'), findsOneWidget);
      expect(api.calls.where((c) => c == 'myClaims()'), hasLength(2));
    });

    testWidgets('one that won’t open asks to try again', (tester) async {
      api.claims = [claimView(3, status: ClaimStatus.challenged)];
      api.fails['myChallenge'] = Exception('down');
      await open(tester);
      await claimsTab(tester);
      await tester.tap(find.text('Answer the questions'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t open the claim. Try again.'), findsOneWidget);
    });

    testWidgets('none yet says so, even without the desks', (tester) async {
      api.fails['deskList'] = Exception('down');
      await open(tester);
      await claimsTab(tester);
      expect(find.text('You haven’t claimed anything yet'), findsOneWidget);
    });

    testWidgets('claims that fail before their tab opens wait for it', (
      tester,
    ) async {
      api.fails['myClaims'] = Exception('down');
      await open(tester);
      await tester.pumpAndSettle();
      await claimsTab(tester);
      expect(find.text('Couldn’t load your claims.'), findsOneWidget);
    });

    testWidgets('claims that won’t load say so', (tester) async {
      // Slower than the reports: their tab is open when they fail.
      final answer = api.hold('myClaims');
      api.fails['myClaims'] = Exception('down');
      await open(tester);
      await tester.tap(find.text('Claims'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t load your claims.'), findsOneWidget);
    });
  });
}
