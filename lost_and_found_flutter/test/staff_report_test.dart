import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';

import 'support/fakes.dart';

ReportMatch _match(
  int itemId, {
  bool atMyDesk = true,
  String? heldAt = 'Snell Library desk',
  List<MatchNote> notes = const [],
  bool newSinceSearch = false,
  DateTime? invitedAt,
  int? claimId,
  ItemStatus status = ItemStatus.active,
}) => ReportMatch(
  itemId: itemId,
  category: 'Wallet/Purse',
  status: status,
  location: 'Snell Library, second floor',
  heldAt: heldAt,
  atMyDesk: atMyDesk,
  invitedAt: invitedAt,
  newSinceSearch: newSinceSearch,
  intakeDate: DateTime(2026, 11, 2),
  notes: notes,
  claimId: claimId,
);

final _report = reportView(
  5,
  hasPhoto: true,
  fields: [
    LossField(field: LossFieldType.colour, value: 'black', sure: true),
    LossField(field: LossFieldType.place, value: 'Snell', sure: false),
  ],
);

/// A loss report as staff read it: the seeker's words and photo, each item
/// it was shown against the record, and asking the seeker in.
void main() {
  late FakeApi api;

  setUp(() async {
    await fakeServer();
    api = useFakeApi();
  });

  Future<void> open(WidgetTester tester, List<ReportMatch> items) async {
    api.matches[5] = ReportMatches(report: _report, items: items);
    await showPage(
      tester,
      opener(() => staffReportPage(5)),
      size: const Size(820, 3000),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('shows what the seeker said, and their photo', (tester) async {
    api.reportPhotos[5] = png;
    await open(tester, []);

    expect(find.text('Report #5'), findsOneWidget);
    expect(
      find.text('“Black leather wallet with a red stitch”'),
      findsOneWidget,
    );
    expect(find.text('Filed Nov 3, 2026 by Ada Lovelace'), findsOneWidget);
    expect(find.text('Colour: black'), findsOneWidget);
    expect(find.text('Where they lost it: Snell (not sure)'), findsOneWidget);
    expect(api.calls, contains('reportPhoto(5)'));
    expect(find.text('Their photo'), findsOneWidget);
    expect(find.text('No items shown yet.'), findsOneWidget);
  });

  testWidgets('each item at this desk is set against its record', (
    tester,
  ) async {
    await open(tester, [
      _match(
        14,
        newSinceSearch: true,
        notes: [
          note('colour', 'black', MatchOutcome.agrees, onRecord: 'black'),
          note('brand', 'Coach', MatchOutcome.differs, onRecord: 'Fossil'),
          note('date', 'last Tuesday', MatchOutcome.notOnRecord),
        ],
      ),
    ]);

    expect(find.text('Wallet/Purse · #14'), findsOneWidget);
    expect(
      find.text(
        'found at Snell Library, second floor · at Snell Library desk · '
        'Nov 2, 2026 · Listed',
      ),
      findsOneWidget,
    );
    expect(find.text('1 same'), findsOneWidget);
    expect(find.text('Same'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('When'), findsOneWidget);
    expect(find.text('Your record: Fossil'), findsOneWidget);
    expect(
      find.textContaining('Listed after their last search.'),
      findsOneWidget,
    );
  });

  testWidgets('another desk’s item is left to that desk', (tester) async {
    await open(tester, [
      _match(15, atMyDesk: false, heldAt: 'Curry Student Center desk'),
      _match(16, atMyDesk: false, heldAt: null),
    ]);
    expect(
      find.text(
        'At Curry Student Center desk: staff there compare it with their '
        'record.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('At another desk: staff there compare it with their record.'),
      findsOneWidget,
    );
    expect(find.text('Ask them to come in'), findsNothing);
  });

  group('asking the seeker in', () {
    testWidgets('is confirmed first, then sent', (tester) async {
      api.afterInvite = ReportMatches(
        report: _report,
        items: [_match(14, invitedAt: DateTime(2026, 11, 21))],
      );
      await open(tester, [_match(14)]);

      await press(tester, find.text('Ask them to come in'));
      expect(find.text('Ask Ada Lovelace to come in?'), findsOneWidget);
      expect(find.textContaining('may have item #14'), findsOneWidget);
      await press(tester, find.text('Ask them in'));

      expect(api.calls, contains('inviteToDesk(5, 14)'));
      expect(
        find.text('Sent. They’ll see it on their home page.'),
        findsOneWidget,
      );
      expect(
        find.text('You asked them to come in on Nov 21, 2026.'),
        findsOneWidget,
      );
      expect(find.text('Ask them to come in'), findsNothing);
    });

    testWidgets('cancelled, sends nothing', (tester) async {
      await open(tester, [_match(14)]);
      await press(tester, find.text('Ask them to come in'));
      await press(tester, find.text('Cancel'));
      expect(api.called('inviteToDesk'), isFalse);
    });

    testWidgets('refused, gives the server’s reason', (tester) async {
      api.fails['inviteToDesk'] = ClaimRejected(
        reason: 'They were already asked.',
      );
      await open(tester, [_match(14)]);
      await press(tester, find.text('Ask them to come in'));
      await press(tester, find.text('Ask them in'));
      expect(find.text('They were already asked.'), findsOneWidget);
    });

    testWidgets('failing, asks to try again', (tester) async {
      api.fails['inviteToDesk'] = Exception('down');
      await open(tester, [_match(14)]);
      await press(tester, find.text('Ask them to come in'));
      await press(tester, find.text('Ask them in'));
      expect(find.text('Couldn’t send it. Try again.'), findsOneWidget);
    });

    testWidgets('is not offered for a claimed or unlisted item', (
      tester,
    ) async {
      await open(tester, [
        _match(14, claimId: 9),
        _match(17, status: ItemStatus.received),
      ]);
      expect(find.text('Ask them to come in'), findsNothing);
      expect(find.textContaining('claim #9'), findsOneWidget);
    });
  });

  testWidgets('an item opens its record', (tester) async {
    api.items[14] = adminItem(14);
    await open(tester, [_match(14)]);
    await press(tester, find.text('Open item'));
    expect(api.calls, contains('adminItem(14)'));
    expect(find.text('Item #14'), findsOneWidget);
  });

  testWidgets('a claim on an item opens its evidence', (tester) async {
    api.fails['evidencePacket'] = Exception('gone');
    await open(tester, [_match(14, claimId: 9)]);
    await press(tester, find.text('Open claim'));
    expect(api.calls, contains('evidencePacket(9)'));
    expect(find.text('Claim #9'), findsOneWidget);
  });
}
