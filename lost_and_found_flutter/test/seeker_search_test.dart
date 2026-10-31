import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/screens/report_lost_item_page.dart';
import 'package:lost_and_found_flutter/screens/search_lost_items_page.dart';

/// M4 front end: details are marked sure or not sure, and nothing a seeker
/// picks is a filter (I2).
void main() {
  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: page));
  }

  testWidgets('each of the six details has a sure switch, on by default', (
    tester,
  ) async {
    await open(tester, const ReportLostItemPage());

    final switches = tester.widgetList<Switch>(find.byType(Switch));
    expect(switches, hasLength(6));
    expect(switches.every((s) => s.value), isTrue);
  });

  testWidgets('an empty report is not sent', (tester) async {
    await open(tester, const ReportLostItemPage());

    await tester.ensureVisible(find.text('Search'));
    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(
      find.text('Describe what you lost, or add a photo of one like it'),
      findsOneWidget,
    );
  });

  testWidgets('the search page has no filters', (tester) async {
    await open(tester, const SearchLostItemsPage());

    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(find.byType(DropdownButton<String>), findsNothing);
  });
}
