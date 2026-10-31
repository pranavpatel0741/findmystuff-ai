import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/challenge_page.dart';

void main() {
  Future<void> open(WidgetTester tester, ChallengeView challenge) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: ChallengePage(challenge: challenge)),
    );
  }

  final questions = [
    'What was inside it?',
    'Describe any stickers, labels or patches on it, and where they are.',
    'Describe any damage or wear, and where it is.',
  ];

  testWidgets('one open answer per question', (tester) async {
    await open(
      tester,
      ChallengeView(claimId: 1, questions: questions, unverifiable: false),
    );
    for (final q in questions) {
      expect(find.text(q), findsOneWidget);
    }
    expect(find.byType(TextField), findsNWidgets(3));
  });

  testWidgets('nothing is sent with a blank answer', (tester) async {
    await open(
      tester,
      ChallengeView(claimId: 1, questions: questions, unverifiable: false),
    );
    await tester.enterText(find.byType(TextField).first, 'my charger');
    await tester.ensureVisible(find.text('Send answers'));
    await tester.tap(find.text('Send answers'));
    await tester.pump();
    expect(find.text('Answer every question'), findsOneWidget);
  });

  testWidgets('an unverifiable item asks nothing and says staff will check', (
    tester,
  ) async {
    await open(
      tester,
      ChallengeView(claimId: 1, questions: [], unverifiable: true),
    );
    expect(find.byType(TextField), findsNothing);
    expect(
      find.textContaining('Staff will look at your claim'),
      findsOneWidget,
    );
  });
}
