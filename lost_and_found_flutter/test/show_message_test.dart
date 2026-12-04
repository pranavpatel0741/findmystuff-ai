import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/widgets/show_message.dart';

void main() {
  late BuildContext page;

  Future<void> open(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );

  Color? shown(WidgetTester tester) =>
      tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor;

  testWidgets('an error is red; anything else takes the theme or a colour', (
    tester,
  ) async {
    await open(tester);
    showMessage(page, 'Saved');
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    expect(shown(tester), isNull);

    showMessage(page, 'Didn’t work', error: true, replace: true);
    await tester.pumpAndSettle();
    expect(shown(tester), Colors.red);

    showMessage(page, 'Logged', color: Colors.teal, replace: true);
    await tester.pumpAndSettle();
    expect(shown(tester), Colors.teal);
  });

  testWidgets('a message waits its turn behind the one showing', (
    tester,
  ) async {
    await open(tester);
    showMessage(page, 'first');
    await tester.pump();
    showMessage(page, 'second');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('first'), findsOneWidget);
    expect(find.text('second'), findsNothing);
  });

  testWidgets('with replace, it shows at once', (tester) async {
    await open(tester);
    showMessage(page, 'first');
    await tester.pump();
    showMessage(page, 'second', replace: true);
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });
}
