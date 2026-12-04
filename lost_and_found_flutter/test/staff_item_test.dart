import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';

import 'support/fakes.dart';

DetailCheck _check(
  int index,
  String detail,
  DetailVerdict verdict, {
  bool zoomed = false,
  String? staff,
}) => DetailCheck(
  source: 'vision',
  index: index,
  detail: detail,
  verdict: verdict,
  zoomed: zoomed,
  staff: staff,
  decidedBy: staff == null ? null : 'Grace Hopper',
);

/// The wallet the desk logged, with everything the desk holding it sees.
AdminItemView _wallet({
  ItemStatus status = ItemStatus.active,
  bool atMyDesk = true,
}) => adminItem(
  14,
  status: status,
  atMyDesk: atMyDesk,
  bin: 'B4',
  colour: 'black',
  features: ['Red stitching along one edge'],
  contentsInside: ['Husky card', 'receipt'],
  finderNote: 'Found under a table by the window',
  finderEmail: 'finder@example.edu',
  personalDetailsInFrames: [2],
  privateDetails: [
    PrivateDetail(
      id: 3,
      kind: 'damage',
      question: 'Describe any damage or wear.',
      detail: 'Scuffed bottom corner',
      addedBy: 'Grace Hopper',
      addedAt: DateTime(2026, 11, 3),
    ),
  ],
  checks: [
    _check(0, 'Initials A.L. inside', DetailVerdict.doubtful, zoomed: true),
    _check(1, 'A coin pocket', DetailVerdict.notVisible),
    _check(2, 'Red stitching', DetailVerdict.confirmed),
    _check(3, 'Coach logo', DetailVerdict.doubtful, staff: 'confirmed'),
  ],
  analysis: ItemAnalysis(
    model: 'gemini-2.5-flash',
    skill: 'wallet',
    photos: 2,
    category: ['Wallet'],
    colours: ['black'],
    brand: 'Coach',
    material: 'leather',
    seen: [
      SeenDetail(detail: 'Red stitching', photo: 1, visibility: 'partial'),
      SeenDetail(detail: 'Coach logo'),
    ],
    writing: ['A.L.'],
    contentsSeen: ['Husky card'],
    fromFinder: ['Found under a table'],
    uncertain: ['Whether the lining is torn'],
    searchText: 'black leather wallet, red stitching',
    searchModel: 'text-embedding-004',
    photoSearch: true,
  ),
);

/// One item as its desk sees it: the record, the intake check, the
/// details staff add, and what can be done with it.
void main() {
  late FakeApi api;

  setUp(() async {
    await fakeServer();
    api = useFakeApi();
  });

  Future<void> open(WidgetTester tester, AdminItemView item) async {
    api.items[item.id] = item;
    // One column: every glyph of the test font is a full em wide, too wide
    // for the page's menus beside each other.
    await showPage(
      tester,
      opener(() => staffItemPage(item.id)),
      size: const Size(820, 4000),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('shows what it is, where it is and what the record holds', (
    tester,
  ) async {
    api.photos[14] = ItemPhotos(photos: [png, png], contents: png);
    await open(tester, _wallet());

    expect(find.text('Item #14'), findsOneWidget);
    expect(find.text('Wallet/Purse · Listed'), findsOneWidget);
    expect(find.text('Found at Snell Library, second floor'), findsOneWidget);
    expect(find.text('At Snell Library desk'), findsOneWidget);
    expect(
      find.text('Personal details in photo frames 2: never published.'),
      findsOneWidget,
    );
    expect(find.text('Photos (staff at this desk only)'), findsOneWidget);
    expect(find.text('Photo 1'), findsOneWidget);
    expect(find.text('Inside'), findsOneWidget);
    expect(find.text('• Red stitching along one edge'), findsOneWidget);
    expect(find.text('Inside: Husky card, receipt'), findsOneWidget);
    expect(find.text('Found under a table by the window'), findsOneWidget);
    expect(
      find.text('Finder: finder@example.edu (can’t claim it)'),
      findsOneWidget,
    );
    expect(find.text('Scuffed bottom corner'), findsOneWidget);
    expect(find.text('Damage or wear · Grace Hopper'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'B4'), findsOneWidget);
  });

  testWidgets('shows how the AI read it', (tester) async {
    await open(tester, _wallet());

    expect(find.text('What the AI read'), findsOneWidget);
    expect(find.text('2 photos · gemini-2.5-flash · wallet'), findsOneWidget);
    expect(
      find.text('Looks like: Wallet, black, Coach, leather'),
      findsOneWidget,
    );
    expect(
      find.text('• Red stitching (photo 1, partly visible)'),
      findsOneWidget,
    );
    expect(find.text('• Coach logo'), findsOneWidget);
    expect(find.text('Writing it read'), findsOneWidget);
    expect(find.text('• Whether the lining is torn'), findsOneWidget);
    expect(find.text('black leather wallet, red stitching'), findsOneWidget);
    expect(
      find.textContaining(
        'by text-embedding-004, and photo 1 is searchable too.',
      ),
      findsOneWidget,
    );
  });

  group('the intake check', () {
    testWidgets('lists what the AI couldn’t confirm', (tester) async {
      await open(tester, _wallet());

      expect(
        find.textContaining('1 confirmed, 2 to check on the item.'),
        findsOneWidget,
      );
      expect(find.text('Initials A.L. inside'), findsOneWidget);
      expect(
        find.text(
          'The photos don’t settle this, even close up. Not asked about '
          'until you confirm it.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'No photo shows this. Not asked about until you confirm it.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Coach logo: confirmed by Grace Hopper'),
        findsOneWidget,
      );
    });

    testWidgets('one staff find on the item is kept for questions', (
      tester,
    ) async {
      await open(tester, _wallet());
      await press(tester, find.text('It’s there').first);
      expect(api.calls, contains('decideDetail(14, vision, 0, present: true)'));
      expect(find.text('Kept for questions'), findsOneWidget);
    });

    testWidgets('one staff can’t find is removed from questions', (
      tester,
    ) async {
      await open(tester, _wallet());
      await press(tester, find.text('Not there').last);
      expect(
        api.calls,
        contains('decideDetail(14, vision, 1, present: false)'),
      );
      expect(find.text('Removed from questions'), findsOneWidget);
    });

    testWidgets('can be run again', (tester) async {
      await open(tester, _wallet());
      await press(tester, find.text('Check the details again'));
      expect(api.calls, contains('recheckDetails(14)'));
      expect(find.text('Checking again: refresh in a minute'), findsOneWidget);
    });

    testWidgets('not run yet says so', (tester) async {
      await open(
        tester,
        adminItem(
          14,
          analysis: ItemAnalysis(
            photos: 1,
            category: [],
            colours: [],
            seen: [],
            writing: [],
            contentsSeen: [],
            fromFinder: [],
            uncertain: [],
            searchText: 'wallet',
            photoSearch: false,
          ),
        ),
      );
      expect(find.text('Not checked yet.'), findsOneWidget);
      expect(find.text('1 photo'), findsOneWidget);
      expect(
        find.textContaining('by the embedding model. A student’s'),
        findsOneWidget,
      );
    });
  });

  group('details staff add', () {
    testWidgets('one is added for the question it answers', (tester) async {
      await open(tester, _wallet());

      await press(tester, find.text('Damage or wear').first);
      await tester.tap(find.text('Writing, engraving or printing').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'A detail only the owner would know'),
        'AL scratched by the zip',
      );
      await press(tester, find.text('Add detail'));

      expect(
        api.calls,
        contains('addPrivateDetail(14, writing, AL scratched by the zip)'),
      );
      expect(find.text('Detail added'), findsOneWidget);
      // The page loads the item again to show it.
      expect(api.calls.where((c) => c == 'adminItem(14)'), hasLength(2));
    });

    testWidgets('one is removed', (tester) async {
      await open(tester, _wallet());
      await press(tester, find.byTooltip('Remove'));
      expect(api.calls, contains('removePrivateDetail(14, 3)'));
      expect(find.text('Detail removed'), findsOneWidget);
    });

    testWidgets('none yet says so', (tester) async {
      await open(tester, adminItem(14));
      expect(find.text('None yet.'), findsOneWidget);
    });
  });

  group('keeping it', () {
    testWidgets('a bin is saved', (tester) async {
      await open(tester, _wallet());
      await tester.enterText(find.widgetWithText(TextField, 'B4'), 'C2');
      await press(tester, find.text('Save'));
      expect(api.calls, contains('setBin(14, C2)'));
      expect(find.text('Bin saved'), findsOneWidget);
    });

    testWidgets('it moves to another desk, never its own', (tester) async {
      await open(tester, _wallet());

      expect(
        tester
            .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Move'))
            .onPressed,
        isNull,
        reason: 'no desk picked yet',
      );
      await press(tester, find.text('Move to desk'));
      expect(find.text('Snell Library desk'), findsNothing);
      await tester.tap(find.text('Curry Student Center desk').last);
      await tester.pumpAndSettle();
      await press(tester, find.text('Move'));

      expect(api.calls, contains('moveItem(14, 2)'));
      expect(find.text('Moved'), findsOneWidget);
    });

    testWidgets('one not listed yet can be listed again', (tester) async {
      await open(tester, _wallet(status: ItemStatus.received));
      expect(find.text('Wallet/Purse · Not listed yet'), findsOneWidget);
      expect(find.textContaining('Not listed yet. Once it is'), findsOne);

      await press(tester, find.text('Try listing it again'));
      expect(api.calls, contains('retryPipeline(14)'));
      expect(find.text('Queued to be read and listed again'), findsOneWidget);
    });

    testWidgets('it is recorded as disposed, with a note', (tester) async {
      await open(tester, _wallet());
      await tester.enterText(
        find.widgetWithText(TextField, 'Disposal note (donated, recycled...)'),
        'Donated',
      );
      await press(tester, find.text('Record as disposed'));
      expect(api.calls, contains('disposeItem(14, note: Donated)'));
      expect(find.text('Recorded as disposed'), findsOneWidget);
    });

    testWidgets('the server’s reason shows when it refuses', (tester) async {
      api.fails['disposeItem'] = ClaimRejected(reason: 'It has a claim.');
      await open(tester, _wallet());
      await press(tester, find.text('Record as disposed'));
      expect(api.calls, contains('disposeItem(14, note: null)'));
      expect(find.text('It has a claim.'), findsOneWidget);
    });

    testWidgets('any other failure asks to try again', (tester) async {
      api.fails['setBin'] = Exception('down');
      await open(tester, _wallet());
      await press(tester, find.text('Save'));
      expect(find.text('That didn’t work. Try again.'), findsOneWidget);
    });
  });

  group('handing over at the counter', () {
    Future<void> start(WidgetTester tester) async {
      await open(tester, _wallet());
      await press(tester, find.text('Hand over at the counter'));
      expect(find.text('Hand over #14'), findsOneWidget);
      expect(find.text('Wallet/Purse · bin B4'), findsOneWidget);
    }

    FilledButton handOver(WidgetTester tester) => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Hand it over'),
    );

    testWidgets('what they say is set against the record', (tester) async {
      api.described = [
        note('colour', 'black', MatchOutcome.agrees, onRecord: 'black'),
        note(
          'brand',
          'Fossil',
          MatchOutcome.differs,
          onRecord: 'Coach',
          sure: false,
        ),
        note('marks', 'a sticker', MatchOutcome.notOnRecord),
      ];
      await start(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'What they said'),
        'black Fossil wallet with a sticker',
      );
      await tester.pump();
      await press(tester, find.text('Compare with your record'));

      expect(
        api.calls,
        contains('checkDescription(14, black Fossil wallet with a sticker)'),
      );
      expect(find.text('1 same'), findsOneWidget);
      expect(find.text('1 different'), findsOneWidget);
      expect(find.text('1 to check'), findsOneWidget);
      expect(find.text('They said “Fossil” (not sure)'), findsOneWidget);
      expect(find.text('Your record: Coach'), findsOneWidget);
      expect(
        find.text('Not in your record: check it on the item'),
        findsOneWidget,
      );
      expect(find.text('Different'), findsOneWidget);
    });

    testWidgets('a comparison that fails says to check by eye', (
      tester,
    ) async {
      api.fails['checkDescription'] = Exception('down');
      await start(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'What they said'),
        'a wallet',
      );
      await tester.pump();
      await press(tester, find.text('Compare with your record'));
      expect(find.text('Couldn’t compare it. Check by eye.'), findsOneWidget);
    });

    testWidgets('nothing to compare says what to read instead', (
      tester,
    ) async {
      await start(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'What they said'),
        'a wallet',
      );
      await tester.pump();
      await press(tester, find.text('Compare with your record'));
      expect(
        find.textContaining('Nothing in their words to compare'),
        findsOneWidget,
      );
    });

    testWidgets('needs a description, their ID and their name', (
      tester,
    ) async {
      await start(tester);
      expect(handOver(tester).onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'What they said'),
        'black wallet, red stitching',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Name on their ID'),
        'Ada Lovelace',
      );
      await tester.pump();
      expect(handOver(tester).onPressed, isNull, reason: 'ID not checked');

      await press(tester, find.text('I checked their photo ID'));
      expect(handOver(tester).onPressed, isNotNull);

      await press(tester, find.text('Hand it over'));
      expect(
        api.calls,
        contains(
          'returnInPerson(14, ownerName: Ada Lovelace, ownerContact: null, '
          'described: black wallet, red stitching, idChecked: true)',
        ),
      );
      expect(find.text('Handed over to Ada Lovelace'), findsOneWidget);
      // Back on the item, loaded again.
      expect(find.text('Item #14'), findsOneWidget);
      expect(api.calls.where((c) => c == 'adminItem(14)'), hasLength(2));
    });

    testWidgets('a refused hand-over stays, with the reason', (tester) async {
      api.fails['returnInPerson'] = ClaimRejected(
        reason: 'It is waiting for a pickup code.',
      );
      await start(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'What they said'),
        'a wallet',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Name on their ID'),
        'Ada Lovelace',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Email or phone (optional)'),
        'ada@example.edu',
      );
      await press(tester, find.text('I checked their photo ID'));
      await press(tester, find.text('Hand it over'));

      expect(
        api.calls.last,
        contains('ownerContact: ada@example.edu'),
      );
      expect(find.text('It is waiting for a pickup code.'), findsOneWidget);
      expect(find.text('Hand over #14'), findsOneWidget);
    });
  });

  group('reports that may be for it', () {
    testWidgets('each opens the report', (tester) async {
      api.reportsFor[14] = [
        reportView(5, alerted: true),
        reportView(6, text: ''),
      ];
      api.matches[5] = ReportMatches(report: reportView(5), items: []);
      await open(tester, _wallet());

      expect(
        find.text(
          'Report #5 by Ada Lovelace · filed Nov 3, 2026 · '
          'not searched since it was listed',
        ),
        findsOneWidget,
      );
      expect(find.text('(details only)'), findsOneWidget);

      await press(tester, find.text('Black leather wallet with a red stitch'));
      expect(find.text('Report #5'), findsOneWidget);

      await press(tester, find.byTooltip('Back'));
      expect(api.calls.where((c) => c == 'itemReports(14)'), hasLength(2));
    });

    testWidgets('none yet says new ones are checked', (tester) async {
      await open(tester, _wallet());
      expect(
        find.textContaining('No open report matches it yet.'),
        findsOneWidget,
      );
    });

    testWidgets('a failed load says so', (tester) async {
      api.fails['itemReports'] = Exception('down');
      await open(tester, _wallet());
      expect(find.text('Couldn’t load reports.'), findsOneWidget);
    });
  });

  group('another desk’s item', () {
    testWidgets('shows where it is and nothing sealed', (tester) async {
      await open(
        tester,
        adminItem(
          14,
          atMyDesk: false,
          seesDetails: false,
          heldAt: 'Curry Student Center desk',
          features: ['Red stitching'],
        ),
      );
      expect(
        find.text(
          'Its photos, record and claims are with the staff at '
          'Curry Student Center desk.',
        ),
        findsOneWidget,
      );
      expect(find.text('• Red stitching'), findsNothing);
      expect(find.text('Bin'), findsNothing);
      expect(find.text('Hand over at the counter'), findsNothing);
    });

    testWidgets('seen in full, but changed only by its own desk', (
      tester,
    ) async {
      await open(
        tester,
        adminItem(14, atMyDesk: false, heldAt: 'Curry Student Center desk'),
      );
      expect(
        find.text(
          'Only staff at Curry Student Center desk can change, move or '
          'release it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Record as disposed'), findsNothing);
    });

    testWidgets('one at no desk yet says any desk can take it', (
      tester,
    ) async {
      await open(tester, adminItem(14, heldAt: null, deskId: null));
      expect(
        find.text('Not at a desk yet: any desk can take it in.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('a handed-over, purged item says what is left', (tester) async {
    await open(
      tester,
      adminItem(
        14,
        status: ItemStatus.closed,
        purged: true,
        unverifiable: true,
        handedOverInPerson: 'To Ada Lovelace, ID checked by Grace Hopper',
      ),
    );
    expect(find.text('Wallet/Purse · Collected'), findsOneWidget);
    expect(find.text('Handed over in person'), findsOneWidget);
    expect(
      find.text('To Ada Lovelace, ID checked by Grace Hopper'),
      findsOneWidget,
    );
    expect(
      find.text('Photos and sealed detail have been deleted.'),
      findsOneWidget,
    );
    expect(find.textContaining('Too little to ask about'), findsOneWidget);
    expect(find.text('Photos (staff at this desk only)'), findsNothing);
  });

  testWidgets('photos that won’t load say so', (tester) async {
    await open(tester, _wallet());
    expect(find.text('Couldn’t load the photos.'), findsOneWidget);
  });

  testWidgets('an item that won’t load says so', (tester) async {
    api.fails['adminItem'] = Exception('gone');
    await open(tester, _wallet());
    expect(find.text('Couldn’t load this item.'), findsOneWidget);
  });
}
