import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/screens/report_found_item_page.dart';

/// M2 acceptance (front end), as changed in M9: the only thing a finder
/// must type is where they found the item. They may add a short note about
/// what the photos can't show; nothing else is typed.
void main() {
  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    const MaterialApp(home: ReportFoundItemPage()),
  );

  testWidgets('the location is the one required field; the note is optional', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(EditableText), findsNWidgets(2));
    expect(
      find.widgetWithText(TextField, 'Where did you find it?'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(
        TextField,
        'Anything the photos can’t show? (optional)',
      ),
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
