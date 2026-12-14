import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/routes.dart';
import 'package:lost_and_found_flutter/screens/interactive_landing_page.dart';
import 'package:lost_and_found_flutter/screens/search_results_page.dart';

import 'support/fakes.dart';

/// The app's own routes: each path opens its page, signed-in pages sit
/// behind sign-in, staff and students land on their own home, and a link
/// missing what it needs goes to My reports.
void main() {
  late FakeApi api;
  late FakeServer server;

  setUp(() async {
    server = await fakeServer();
    api = useFakeApi();
  });

  Future<void> open(
    WidgetTester tester,
    String path, {
    Object? extra,
    Size size = const Size(1200, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router.go(path, extra: extra);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        // The sign-in page's background rests, so the page settles.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String where() => router.routerDelegate.currentConfiguration.uri.toString();

  group('signed in', () {
    setUp(() => server.signIn());

    testWidgets('a student’s home is their dashboard', (tester) async {
      await open(tester, '/dashboard');
      expect(api.calls, contains('isAdmin()'));
      expect(find.text('Lost something?'), findsOneWidget);
    });

    testWidgets('desk staff land on the console', (tester) async {
      api.admin = true;
      await open(tester, '/admin');
      expect(find.text('Desk staff'), findsOneWidget);
      expect(find.text('Today at your desk'), findsOneWidget);
    });

    testWidgets('a student can’t log found items', (tester) async {
      await open(tester, '/report-found');
      expect(find.text('Lost something?'), findsOneWidget);
    });

    for (final (path, title) in [
      ('/report-lost', 'Report a lost item'),
      ('/search', 'Search found items'),
      ('/my-reports', 'My reports'),
      ('/assistants', 'Campus assistant'),
    ]) {
      testWidgets('$path opens $title', (tester) async {
        await open(tester, path);
        expect(find.text(title), findsWidgets);
      });
    }

    testWidgets('/profile opens the profile', (tester) async {
      await open(tester, '/profile');
      expect(find.text('My profile'), findsOneWidget);
      expect(server.callsTo('userProfile.getMyProfile'), hasLength(1));
    });

    testWidgets('/inbox opens the inbox', (tester) async {
      server.answers['notices.mine'] = (_) => <NoticeView>[];
      await open(tester, '/inbox');
      expect(server.callsTo('notices.mine'), hasLength(1));
    });

    testWidgets('a claim opens with its questions', (tester) async {
      await open(
        tester,
        '/claim',
        extra: ChallengeView(
          claimId: 4,
          questions: ['What is written inside?'],
          unverifiable: false,
        ),
      );
      expect(find.text('What is written inside?'), findsOneWidget);
    });

    testWidgets('results open with what was found', (tester) async {
      await open(
        tester,
        '/results',
        extra: LossReportResult(reportId: 3, items: []),
      );
      expect(where(), '/results');
      expect(find.byType(SearchResultsPage), findsOneWidget);
    });

    testWidgets('a report link searches that report again', (tester) async {
      await open(tester, '/reports/12');
      expect(api.calls, contains('searchAgain(12)'));
      expect(find.byType(SearchResultsPage), findsOneWidget);
    });

    for (final path in ['/claim', '/results', '/reports/abc']) {
      testWidgets('$path without what it needs goes to My reports', (
        tester,
      ) async {
        await open(tester, path);
        expect(where(), '/my-reports');
        expect(find.text('My reports'), findsOneWidget);
      });
    }
  });

  testWidgets('signed out, a signed-in page asks to sign in', (tester) async {
    await open(tester, '/dashboard');
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(api.called('isAdmin'), isFalse);
  });

  group('public pages', () {
    // The landing pages animate without end, so frames are pumped by
    // hand; their top bar and footer can't fit the test font, so their
    // layout errors are dropped (as in layout_test.dart).
    Future<void> visit(WidgetTester tester, String path) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      router.go(path);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        tester.takeException();
      }
    }

    testWidgets('the removed About and Features pages land on How it works', (
      tester,
    ) async {
      for (final old in ['/about', '/features']) {
        await visit(tester, old);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/how-it-works',
          reason: old,
        );
      }
    });

    testWidgets('/desks lists every desk', (tester) async {
      api.deskInfos = [
        DeskInfo(
          name: 'Snell Library desk',
          location: 'Snell Library, ground floor',
          hours: '8am to 10pm',
        ),
      ];
      await visit(tester, '/desks');
      expect(api.calls, contains('deskList()'));
      expect(find.text('Lost-and-found desks'), findsOneWidget);
      expect(find.text('Snell Library desk'), findsOneWidget);
      expect(find.text('Snell Library, ground floor'), findsOneWidget);
    });

    testWidgets('/desks with none listed says so', (tester) async {
      await visit(tester, '/desks');
      expect(find.text('No desks are listed yet.'), findsOneWidget);
    });

    testWidgets('/desks that won’t load says so', (tester) async {
      api.fails['deskList'] = Exception('down');
      await visit(tester, '/desks');
      expect(
        find.text('Couldn’t load the desks. Try again soon.'),
        findsOneWidget,
      );
    });

    testWidgets('an unknown path shows the landing page', (tester) async {
      await visit(tester, '/no-such-page');
      expect(find.byType(InteractiveLandingPage), findsOneWidget);
    });
  });
}
