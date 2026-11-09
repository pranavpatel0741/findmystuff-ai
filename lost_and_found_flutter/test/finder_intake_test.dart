import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/screens/report_found_item_page.dart';

/// Desk intake (M12): staff log a found item at their desk. The location is
/// the one typed field they must fill; what the finder told them and the
/// finder's email are optional.
void main() {
  Future<void> open(
    WidgetTester tester, {
    String? desk = 'Marino front desk',
  }) => tester.pumpWidget(
    MaterialApp(home: ReportFoundItemPage(loadDesk: () async => desk)),
  );

  testWidgets('the location is required; the finder fields are optional', (
    tester,
  ) async {
    await open(tester);
    await tester.pump();

    expect(find.text('Log a found item'), findsOneWidget);
    expect(find.text('Logging at Marino front desk'), findsOneWidget);
    expect(find.byType(EditableText), findsNWidgets(3));
    expect(
      find.widgetWithText(TextField, 'Where was it found?'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextField, 'What the finder told you (optional)'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextField, 'Finder’s email (optional)'),
      findsOneWidget,
    );
  });

  testWidgets('staff at no desk are told so', (tester) async {
    await open(tester, desk: null);
    await tester.pump();
    expect(find.textContaining('You’re not at a desk yet'), findsOneWidget);
  });

  testWidgets('it will not submit with fewer than 3 photos', (tester) async {
    await open(tester);

    await tester.ensureVisible(find.text('Log item'));
    await tester.tap(find.text('Log item'));
    await tester.pump();

    expect(find.text('Add at least 3 photos'), findsOneWidget);
  });
}
