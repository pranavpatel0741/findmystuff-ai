import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/people_page.dart';

import 'support/fakes.dart';

/// People & desks: each desk with its staff, then the students. Read-only.
void main() {
  late FakeApi api;

  setUp(() async {
    final server = await fakeServer();
    await server.signIn();
    api = useFakeApi();
  });

  testWidgets('each desk with its staff, then the students', (tester) async {
    api.peopleView = PeopleView(
      desks: [
        DeskInfo(
          name: 'Marino Center front desk',
          location: 'Marino Center, ground floor',
          hours: '6am to 11pm',
        ),
        DeskInfo(name: 'Snell Library desk'),
      ],
      accounts: [
        PersonView(email: 'alex@demo.test', name: 'Alex', staff: false),
        PersonView(email: 'helper@demo.test', staff: true),
        PersonView(
          email: 'marino.desk@demo.test',
          name: 'Marino Desk',
          staff: true,
          desk: 'Marino Center front desk',
        ),
      ],
      more: false,
    );
    await showPage(tester, const PeoplePage());

    expect(api.calls, contains('people()'));
    expect(find.text('Desks (2)'), findsOneWidget);
    expect(find.text('Marino Center front desk'), findsOneWidget);
    expect(
      find.text('Marino Center, ground floor · 6am to 11pm'),
      findsOneWidget,
    );
    expect(find.text('Marino Desk'), findsOneWidget);
    expect(find.text('marino.desk@demo.test'), findsOneWidget);
    // A desk nobody staffs says so.
    expect(find.text('No staff yet.'), findsOneWidget);
    // Staff with no desk and no name show their address.
    expect(find.text('Staff with no desk (1)'), findsOneWidget);
    expect(find.text('helper@demo.test'), findsOneWidget);
    expect(find.text('Students (1)'), findsOneWidget);
    expect(find.text('Alex'), findsOneWidget);
    expect(find.textContaining('Only the first'), findsNothing);
  });

  testWidgets('a long list says only the first are shown', (tester) async {
    api.peopleView = PeopleView(
      desks: [],
      accounts: [PersonView(email: 'a@demo.test', staff: false)],
      more: true,
    );
    await showPage(tester, const PeoplePage());
    expect(find.text('Only the first 1 accounts are shown.'), findsOneWidget);
  });

  testWidgets('a failure can be tried again', (tester) async {
    api.fails['people'] = Exception('down');
    await showPage(tester, const PeoplePage());
    expect(find.text('Couldn’t load the people. Try again.'), findsOneWidget);

    api.fails.remove('people');
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Students (0)'), findsOneWidget);
    expect(find.text('No student accounts yet.'), findsOneWidget);
  });
}
