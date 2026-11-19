import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/widgets/desk_invite_card.dart';

/// A desk that may have a student's item says where to go and how.
void main() {
  DeskInviteView invite({String? location, String? hours}) => DeskInviteView(
    reportId: 30,
    item: ItemSummary(
      id: 22,
      type: ItemType.found,
      category: 'Clothing',
      status: ItemStatus.active,
      dateLostFound: DateTime.utc(2026, 11, 1),
      heldAt: 'Marino Center front desk',
    ),
    desk: DeskInfo(
      name: 'Marino Center front desk',
      location: location,
      hours: hours,
    ),
    invitedAt: DateTime.utc(2026, 11, 9),
  );

  testWidgets('names the desk and item, with where and when to go', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DeskInviteCard(
            invite: invite(location: 'Marino Center, 1st floor', hours: '9-5'),
            onClaim: () => tapped.add('claim'),
            onReport: () => tapped.add('report'),
          ),
        ),
      ),
    );

    expect(
      find.text('Marino Center front desk may have your item'),
      findsOneWidget,
    );
    expect(find.text('Clothing · #22'), findsOneWidget);
    expect(find.text('Marino Center, 1st floor'), findsOneWidget);
    expect(find.text('9-5'), findsOneWidget);
    expect(find.textContaining('student ID'), findsOneWidget);

    await tester.tap(find.text('Claim it'));
    await tester.tap(find.text('See your report'));
    expect(tapped, ['claim', 'report']);
  });

  testWidgets('a desk without a location or hours still says where', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DeskInviteCard(
            invite: invite(),
            onClaim: () {},
            onReport: () {},
          ),
        ),
      ),
    );
    expect(
      find.text('Marino Center front desk may have your item'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.schedule), findsNothing);
  });
}
