import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';

AdminItemView _item(int id, String category, {String? heldAt}) => AdminItemView(
  id: id,
  category: category,
  status: ItemStatus.active,
  location: 'Snell Library',
  heldAt: heldAt,
  atMyDesk: heldAt == null,
  seesDetails: heldAt == null,
  flags: [],
  intakeDate: DateTime.utc(2026, 11, 1),
  features: [],
  contentsInside: [],
  privateDetails: [],
  checks: [],
  personalDetailsInFrames: [],
  unverifiable: false,
  dueForDisposal: false,
  purged: false,
);

/// A desk looks things up by words first; the AI's closest are suggestions.
void main() {
  final searched = <String>[];

  Future<void> open(WidgetTester tester, InventorySearch found) async {
    searched.clear();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: itemsTabFor(
            browse: (_) async => [_item(1, 'Umbrella')],
            search: (text, _) async {
              searched.add(text);
              return found;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(TextField), words);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  testWidgets('word matches come first, the AI’s are folded away', (
    tester,
  ) async {
    await open(
      tester,
      InventorySearch(
        items: [
          _item(8, 'Wallet/Purse'),
          _item(9, 'Keys', heldAt: 'Curry desk'),
          _item(13, 'Electronics'),
        ],
        byAi: [9, 13],
      ),
    );
    await search(tester, 'wallet');

    expect(searched, ['wallet']);
    expect(find.text('Wallet/Purse · #8'), findsOneWidget);
    expect(find.text('Umbrella · #1'), findsNothing, reason: 'not browsing');
    expect(find.text('AI suggests 2 more'), findsOneWidget);
    expect(find.text('Keys · #9'), findsNothing);

    await tester.tap(find.text('AI suggests 2 more'));
    await tester.pumpAndSettle();
    expect(find.text('Keys · #9'), findsOneWidget);
    expect(find.text('AI suggests'), findsNWidgets(2));
    expect(find.textContaining('Curry desk'), findsOneWidget);
  });

  testWidgets('with no word match, the AI’s closest show', (tester) async {
    await open(
      tester,
      InventorySearch(items: [_item(22, 'Clothing')], byAi: [22]),
    );
    await search(tester, 'red sneaker');

    expect(find.text('Closest by AI: check each one'), findsOneWidget);
    expect(find.text('Clothing · #22'), findsOneWidget);
  });

  testWidgets('without the AI, staff are told the words alone searched', (
    tester,
  ) async {
    const note = 'The AI search isn’t available right now.';
    await open(
      tester,
      InventorySearch(items: [_item(8, 'Wallet/Purse')], byAi: [], note: note),
    );
    await search(tester, 'wallet');

    expect(find.text(note), findsOneWidget);
    expect(find.text('Wallet/Purse · #8'), findsOneWidget);
    expect(
      find.text('Ask them to describe it before you show them any photo.'),
      findsOneWidget,
    );
  });

  testWidgets('an empty search keeps the desk’s list and asks nothing', (
    tester,
  ) async {
    await open(tester, InventorySearch(items: [], byAi: []));
    await search(tester, '   ');

    expect(searched, isEmpty);
    expect(find.text('Umbrella · #1'), findsOneWidget);
  });

  testWidgets('clearing a search goes back to the desk’s list', (
    tester,
  ) async {
    await open(tester, InventorySearch(items: [], byAi: []));
    await search(tester, 'scarf');
    expect(
      find.text('Nothing at any desk matches. Try other words or a photo.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Clear the search'));
    await tester.pumpAndSettle();
    expect(find.text('Umbrella · #1'), findsOneWidget);
  });
}
