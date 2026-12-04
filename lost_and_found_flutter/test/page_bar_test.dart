import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_flutter/widgets/page_bar.dart';

Widget _page(String name, {String parent = '/dashboard'}) => Scaffold(
  appBar: PageBar(title: Text('Page $name'), parent: parent, bell: false),
  body: Builder(
    builder: (context) => Column(
      children: [
        TextButton(
          onPressed: () => context.push('/b'),
          child: const Text('open b'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => _page('inner')),
          ),
          child: const Text('open inner'),
        ),
      ],
    ),
  ),
);

GoRouter _router(String start) => GoRouter(
  initialLocation: start,
  routes: [
    GoRoute(path: '/dashboard', builder: (_, _) => const Text('home')),
    GoRoute(path: '/a', builder: (_, _) => _page('a')),
    GoRoute(
      path: '/b',
      builder: (_, _) => _page('b', parent: '/a'),
    ),
  ],
);

void main() {
  testWidgets('Back returns to the page you came from', (tester) async {
    final router = _router('/dashboard');
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/b');
    await tester.pumpAndSettle();
    expect(find.text('Page b'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    // Came from home, so back home: not to its parent.
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('opened from a link, Back goes to the page it belongs under', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: _router('/b')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Page a'), findsOneWidget);
  });

  testWidgets('Home closes every page on top and goes home', (tester) async {
    final router = _router('/a');
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open inner'));
    await tester.pumpAndSettle();
    expect(find.text('Page inner'), findsOneWidget);

    await tester.tap(find.byTooltip('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Page inner'), findsNothing);
  });

  test('every signed-in page uses the shared bar', () {
    // Only the two homes draw their own: they are where Home goes.
    const ownBar = {
      'lib/screens/app_dashboard_page.dart': 1,
      'lib/screens/admin_claims_page.dart': 1,
    };
    final files = [
      // The staff console's parts too, in lib/screens/admin_claims.
      ...Directory('lib/screens').listSync(recursive: true).whereType<File>(),
      File('lib/routes.dart'),
    ];
    for (final f in files) {
      final bars = RegExp(r'\bAppBar\(').allMatches(f.readAsStringSync());
      expect(
        bars.length,
        ownBar[f.path] ?? 0,
        reason: '${f.path} should use PageBar',
      );
    }
  });
}
