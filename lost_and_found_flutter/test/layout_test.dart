import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';
import 'package:lost_and_found_flutter/screens/challenge_page.dart';
import 'package:lost_and_found_flutter/screens/how_it_works_page.dart';
import 'package:lost_and_found_flutter/screens/how_the_ai_works_page.dart';
import 'package:lost_and_found_flutter/screens/photo_credits_page.dart';
import 'package:lost_and_found_flutter/screens/search_results_page.dart';
import 'package:lost_and_found_flutter/widgets/desk_invite_card.dart';
import 'package:lost_and_found_flutter/widgets/page_bar.dart';
import 'package:lost_and_found_flutter/widgets/responsive.dart';

/// The screens students and desk staff use, at the sizes they use them:
/// phones, tablets either way up, a desktop, and a phone with larger text.
const _sizes = {
  'phone 360': Size(360, 800),
  'phone 390': Size(390, 844),
  'tablet portrait': Size(768, 1024),
  'tablet landscape': Size(1180, 820),
  'desktop': Size(1440, 900),
};

Future<void> _show(
  WidgetTester tester,
  Size size,
  Widget page, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

/// Every size, and the smallest phone with text at 130%.
void _everySize(
  String name,
  Widget Function() page,
  void Function(WidgetTester tester, String size)? check,
) {
  for (final MapEntry(key: label, value: size) in _sizes.entries) {
    testWidgets('$name fits a $label', (tester) async {
      await _show(tester, size, page());
      expect(tester.takeException(), isNull);
      check?.call(tester, label);
    });
  }
  testWidgets('$name fits a phone with larger text', (tester) async {
    await _show(tester, const Size(360, 800), page(), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });
}

ItemSummary _summary(int id) => ItemSummary(
  id: id,
  type: ItemType.found,
  status: ItemStatus.active,
  category: 'Bag/Backpack',
  dateLostFound: DateTime.utc(2026, 11, 18),
  heldAt: 'Marino Center front desk',
);

AdminItemView _item(int id) => AdminItemView(
  id: id,
  category: 'Wallet/Purse',
  status: ItemStatus.active,
  location: 'Marino Recreation Center, second floor',
  heldAt: 'Marino Center front desk',
  atMyDesk: true,
  seesDetails: true,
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

void main() {
  _everySize(
    'search results',
    () => SearchResultsPage(
      result: LossReportResult(
        reportId: 1,
        items: [for (var i = 1; i <= 5; i++) _summary(i)],
        yourClaims: [2],
      ),
    ),
    (tester, size) {
      // One card a row on a phone, more side by side on wider screens.
      final first = tester.getTopLeft(find.text('Bag/Backpack').at(0));
      final second = tester.getTopLeft(find.text('Bag/Backpack').at(1));
      expect(
        first.dy == second.dy,
        size.startsWith('phone') ? isFalse : isTrue,
        reason: size,
      );
      expect(find.text('Your claim'), findsOneWidget);
    },
  );

  _everySize(
    'the claim questions',
    () => ChallengePage(
      challenge: ChallengeView(
        claimId: 1,
        questions: [
          'What is inside the front pocket, and what does it look like?',
          'Is there a brand name or logo on it? Which one?',
        ],
        unverifiable: false,
      ),
    ),
    null,
  );

  _everySize(
    'a desk asking a student in',
    () => Scaffold(
      appBar: const PageBar(title: Text('Lost something?'), bell: false),
      body: ListView(
        children: [
          DeskInviteCard(
            invite: DeskInviteView(
              reportId: 1,
              item: _summary(4),
              desk: DeskInfo(
                name: 'Marino Center front desk',
                location: 'Marino Center, ground floor entrance',
                hours: '6am to 11pm',
              ),
              invitedAt: DateTime.utc(2026, 11, 18),
            ),
            onClaim: () {},
            onReport: () {},
          ),
        ],
      ),
    ),
    null,
  );

  _everySize(
    'the desk inventory',
    () => Scaffold(
      body: itemsTabFor(
        browse: (_) async => [for (var i = 1; i <= 6; i++) _item(i)],
        search: (_, _) async => InventorySearch(items: [], byAi: []),
      ),
    ),
    null,
  );

  _everySize(
    'how the AI works',
    () => const Scaffold(body: SingleChildScrollView(child: HowTheAiWorks())),
    (tester, size) {
      double top(String agent) =>
          tester.getTopLeft(find.byKey(ValueKey('agent-$agent'))).dy;
      // Four agents a stage: one a row on a phone, two on a tablet held
      // upright, all four side by side when there is room.
      expect(top('embed') == top('intake-vision'), !size.startsWith('phone'));
      expect(
        top('blur-view') == top('intake-vision'),
        size == 'tablet landscape' || size == 'desktop',
        reason: size,
      );
    },
  );

  _everySize(
    'photo credits',
    () => const Scaffold(body: SingleChildScrollView(child: PhotoCredits())),
    null,
  );

  group('how the AI works is linked', () {
    // The landing pages animate their background without end, so frames
    // are pumped by hand instead of waiting for them to settle. Their top
    // bar and footer can't fit the test font, whose every glyph is a full
    // em wide, so their layout errors are dropped: these tests check where
    // the links go, the page's own layout is checked above, and the bar
    // and footer are checked in a browser.
    void ignoreChrome(WidgetTester tester) => tester.takeException();

    Future<void> open(WidgetTester tester, Size size, String start) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: start,
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('home')),
          GoRoute(
            path: '/how-it-works',
            builder: (_, _) => const HowItWorksPage(),
          ),
          GoRoute(
            path: '/how-the-ai-works',
            builder: (_, _) => const HowTheAiWorksPage(),
          ),
          GoRoute(
            path: '/photo-credits',
            builder: (_, _) => const PhotoCreditsPage(),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump(const Duration(milliseconds: 100));
      ignoreChrome(tester);
    }

    Future<void> tap(WidgetTester tester, Finder target) async {
      // To the middle: at the top it would sit under the fixed top bar.
      await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      ignoreChrome(tester);
    }

    testWidgets('from How It Works', (tester) async {
      await open(tester, const Size(390, 844), '/how-it-works');
      await tap(tester, find.text('How the AI works'));
      expect(find.byType(HowTheAiWorks), findsOneWidget);
    });

    testWidgets('from the footer', (tester) async {
      await open(tester, const Size(390, 844), '/how-it-works');
      await tap(tester, find.text('How the AI Works').last);
      expect(find.byType(HowTheAiWorks), findsOneWidget);
    });

    testWidgets('photo credits, from the footer', (tester) async {
      await open(tester, const Size(390, 844), '/how-it-works');
      await tap(tester, find.text('Photo credits').last);
      expect(find.byType(PhotoCredits), findsOneWidget);
    });
  });

  group('two columns', () {
    Widget pane() => const SingleChildScrollView(
      child: TwoPane(start: [Text('left')], end: [Text('right')]),
    );

    testWidgets('side by side on a tablet held sideways', (tester) async {
      await _show(tester, const Size(1180, 820), Scaffold(body: pane()));
      expect(
        tester.getTopLeft(find.text('left')).dy,
        tester.getTopLeft(find.text('right')).dy,
      );
    });

    testWidgets('one under the other on a tablet held upright', (
      tester,
    ) async {
      await _show(tester, const Size(820, 1180), Scaffold(body: pane()));
      expect(
        tester.getTopLeft(find.text('right')).dy,
        greaterThan(tester.getTopLeft(find.text('left')).dy),
      );
    });
  });
}
