import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/screens/report_found_item_page.dart';

/// M2 acceptance (front end): the finder types nothing but where they found
/// the item. The spec's "grep for <input>" becomes: exactly one editable
/// text field on the intake screen, and it is the location.
void main() {
  Future<void> open(WidgetTester tester) => tester.pumpWidget(
        const MaterialApp(home: ReportFoundItemPage()),
      );

  testWidgets('the only text field is the location', (tester) async {
    await open(tester);

    expect(find.byType(EditableText), findsOneWidget);
    expect(
      find.widgetWithText(TextField, 'Where did you find it?'),
      findsOneWidget,
    );
  });

  testWidgets('it will not submit with fewer than 3 photos', (tester) async {
    await open(tester);

    await tester.ensureVisible(find.text('Hand it in'));
    await tester.tap(find.text('Hand it in'));
    await tester.pump();

    expect(find.text('Add at least 3 photos'), findsOneWidget);
  });
}
