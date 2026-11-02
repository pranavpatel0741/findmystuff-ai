import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/report_results_page.dart';

/// A campus agent's "open in the app" link lands on a report's results.
void main() {
  testWidgets('a link to another report loads that report', (tester) async {
    final loaded = <int>[];
    final never = Completer<LossReportResult>();
    Future<LossReportResult> load(int id) {
      loaded.add(id);
      return never.future;
    }

    Widget app(int id) => MaterialApp(home: reportResultsFor(id, load: load));

    await tester.pumpWidget(app(1));
    await tester.pumpWidget(app(1));
    expect(loaded, [1], reason: 'the same report is not searched twice');

    await tester.pumpWidget(app(2));
    expect(loaded, [1, 2], reason: 'another report is searched, not reused');
  });

  testWidgets('someone else\'s report shows the server\'s reason', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: reportResultsFor(
          2,
          load: (_) async =>
              throw LossReportRejected(reason: 'That report is not yours.'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('That report is not yours.'), findsOneWidget);
  });
}
