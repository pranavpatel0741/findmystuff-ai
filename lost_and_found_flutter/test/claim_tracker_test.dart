import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/widgets/claim_tracker.dart';

void main() {
  const desk = 'Marino Center front desk';

  ClaimView claim(
    ClaimStatus status, {
    String? code,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) => ClaimView(
    claimId: 1,
    itemId: 2,
    category: 'Backpack',
    status: status,
    message: 'The server’s words',
    heldAt: desk,
    pickupCode: code,
    collectBy: collectBy,
    collectedAt: collectedAt,
  );

  Future<void> show(WidgetTester tester, ClaimView c, {DeskInfo? info}) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClaimTracker(claim: c, desk: info, onAnswer: () {}),
        ),
      ),
    );
  }

  test('each state is a step along the way', () {
    expect(
      [
        for (final s in [
          ClaimStatus.challenged,
          ClaimStatus.inReview,
          ClaimStatus.released,
        ])
          ClaimTracker.stepsDone(claim(s)),
      ],
      [0, 1, 3],
    );
    final collected = claim(
      ClaimStatus.released,
      collectedAt: DateTime.utc(2026, 11, 9),
    );
    expect(ClaimTracker.stepsDone(collected), 4);
    expect(ClaimTracker.label(collected), 'Collected');
    // A failed challenge and a no look the same to the claimant.
    expect(
      ClaimTracker.label(claim(ClaimStatus.notVerified)),
      ClaimTracker.label(claim(ClaimStatus.rejected)),
    );
  });

  testWidgets('approved: the code, the desk, its hours, the date', (
    tester,
  ) async {
    await show(
      tester,
      claim(
        ClaimStatus.released,
        code: 'K7Q42M',
        collectBy: DateTime.now().add(const Duration(days: 7)),
      ),
      info: DeskInfo(
        name: desk,
        location: 'Marino Center, 1st floor',
        hours: '6am to 11pm',
      ),
    );
    expect(find.text('K7Q-42M'), findsOneWidget);
    expect(find.text('Marino Center, 1st floor'), findsOneWidget);
    expect(find.text('Open 6am to 11pm'), findsOneWidget);
    expect(find.textContaining('Collect by'), findsOneWidget);
    expect(find.textContaining('overdue'), findsNothing);
  });

  testWidgets('no code before approval, and a way back to the questions', (
    tester,
  ) async {
    await show(tester, claim(ClaimStatus.challenged));
    expect(find.text('Your pickup code'), findsNothing);
    expect(find.text('Answer the questions'), findsOneWidget);

    await show(tester, claim(ClaimStatus.notVerified));
    expect(find.text('Your pickup code'), findsNothing);
    expect(find.text('Answer the questions'), findsNothing);
    expect(find.textContaining('another try'), findsOneWidget);
  });

  testWidgets('past the date, it says so', (tester) async {
    await show(
      tester,
      claim(
        ClaimStatus.released,
        code: 'K7Q42M',
        collectBy: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );
    expect(find.textContaining('overdue'), findsOneWidget);
  });
}
