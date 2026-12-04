import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/admin_claims_page.dart';

import 'support/fakes.dart';

EvidencePacket _packet({
  ClaimStatus status = ClaimStatus.inReview,
  bool unverifiable = false,
  bool hasPhoto = false,
  PhotoCheckView? photoCheck,
  DateTime? collectBy,
  String reportText = 'Silver keys on a red lanyard',
}) => EvidencePacket(
  claimId: 7,
  itemId: 14,
  category: 'Keys',
  status: status,
  openedAt: DateTime(2026, 11, 10),
  identity: 'Signed in as ada@example.edu',
  reportFiledAt: DateTime(2026, 11, 8),
  reportText: reportText,
  reportFields: [
    LossField(field: LossFieldType.colour, value: 'red', sure: false),
  ],
  reportLostAt: DateTime(2026, 11, 7),
  reportHasPhoto: hasPhoto,
  reportPredatesListing: true,
  answers: [
    GradedAnswer(
      question: 'What is on the keyring?',
      sealedDetail: 'A brass bottle opener',
      source: 'vision',
      answer: 'a bottle opener',
      result: GradeResult.consistent,
    ),
  ],
  consistent: 1,
  required: 1,
  passed: true,
  unverifiable: unverifiable,
  contentsMatched: false,
  tier: 2,
  tierReason: 'answers match the record',
  photoCheck: photoCheck,
  matchNotes: [
    note('colour', 'red', MatchOutcome.agrees, onRecord: 'red'),
  ],
  collectBy: collectBy,
);

/// A claim as desk staff decide it: what the claimant sent against the
/// record, the AI's grading, and the decision buttons.
void main() {
  late FakeApi api;

  setUp(() async {
    await fakeServer();
    api = useFakeApi();
    api.items[14] = adminItem(14, category: 'Keys', bin: 'A3', colour: 'red');
  });

  Future<void> open(WidgetTester tester, EvidencePacket packet) async {
    api.packets[7] = packet;
    // One column: every glyph of the test font is a full em wide, too wide
    // for the item page's menus beside each other.
    await showPage(
      tester,
      opener(() => staffClaimPage(7)),
      size: const Size(820, 2400),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('shows their report and the AI’s grading', (tester) async {
    await open(tester, _packet());

    expect(find.text('Claim #7'), findsOneWidget);
    expect(find.text('Keys · Needs a decision'), findsOneWidget);
    expect(find.text('Silver keys on a red lanyard'), findsOneWidget);
    expect(find.text('red (not sure)'), findsOneWidget);
    expect(find.text('Nov 7, 2026'), findsOneWidget);
    expect(find.text('2: answers match the record'), findsOneWidget);
    expect(
      find.text('1 of 1 consistent, 1 needed: passed'),
      findsOneWidget,
    );
    expect(
      find.text('Reported lost before the item was listed'),
      findsOneWidget,
    );
    expect(find.text('Signed in as ada@example.edu'), findsOneWidget);
    expect(find.text('What is on the keyring?'), findsOneWidget);
    expect(find.text('On record (vision)'), findsOneWidget);
    expect(find.text('consistent'), findsOneWidget);
    // Their words against the record.
    expect(find.text('1 same'), findsOneWidget);
    expect(find.text('Your record: red'), findsOneWidget);
  });

  testWidgets('shows the item claimed, where it is kept', (tester) async {
    final semantics = tester.ensureSemantics();
    api.photos[14] = ItemPhotos(photos: [png]);
    await open(tester, _packet());

    expect(api.calls, containsAll(['adminItem(14)', 'itemPhotos(14)']));
    expect(find.text('For your item #14 · Keys'), findsOneWidget);
    expect(
      find.text(
        'Listed · red · bin A3 · logged Nov 2, 2026 · '
        'found at Snell Library, second floor',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Photo of item #14'), findsOneWidget);

    await press(tester, 'Open its record and photos');
    expect(find.text('Item #14'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an item at another desk says where it is', (tester) async {
    api.items[14] = adminItem(
      14,
      category: 'Keys',
      atMyDesk: false,
      heldAt: 'Curry Student Center desk',
    );
    await open(tester, _packet());
    expect(find.text('At Curry Student Center desk'), findsOneWidget);
  });

  testWidgets('an item that won’t load says so', (tester) async {
    api.fails['adminItem'] = Exception('gone');
    await open(tester, _packet());
    expect(find.text('Couldn’t load the item.'), findsOneWidget);
  });

  testWidgets('releasing sends the proof and the reason, then closes', (
    tester,
  ) async {
    await open(tester, _packet());

    await press(tester, 'Proved it in person');
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'Reason (needed to release on weak evidence)',
      ),
      '  Unlocked the phone  ',
    );
    await press(tester, 'Release');

    expect(
      api.calls,
      contains(
        'releaseClaim(7, possessionProof: true, reason: Unlocked the phone)',
      ),
    );
    expect(find.text('Released'), findsOneWidget);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('rejecting with no reason sends none', (tester) async {
    await open(tester, _packet(status: ClaimStatus.notVerified));
    expect(find.text('Keys · Challenge not passed'), findsOneWidget);

    await press(tester, 'Reject');
    expect(api.calls, contains('rejectClaim(7, reason: null)'));
    expect(find.text('Rejected'), findsOneWidget);
  });

  testWidgets('the server’s reason shows when it refuses, and the page '
      'stays', (tester) async {
    api.fails['releaseClaim'] = ClaimRejected(
      reason: 'Weak evidence: give a reason.',
    );
    await open(tester, _packet());
    await press(tester, 'Release');
    expect(find.text('Weak evidence: give a reason.'), findsOneWidget);
    expect(find.text('Claim #7'), findsOneWidget);
  });

  testWidgets('any other failure asks to try again', (tester) async {
    api.fails['rejectClaim'] = Exception('down');
    await open(tester, _packet());
    await press(tester, 'Reject');
    expect(find.text('That didn’t work. Try again.'), findsOneWidget);
  });

  testWidgets('an unanswered claim can only be closed', (tester) async {
    await open(tester, _packet(status: ClaimStatus.challenged));
    expect(find.text('Release'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Reason'),
      'No answers in two weeks',
    );
    await press(tester, 'Close unanswered claim');
    expect(
      api.calls,
      contains('rejectClaim(7, reason: No answers in two weeks)'),
    );
    expect(find.text('Closed'), findsOneWidget);
  });

  testWidgets('a pickup past its date can go back on the shelf', (
    tester,
  ) async {
    await open(
      tester,
      _packet(status: ClaimStatus.released, collectBy: DateTime(2020, 3, 4)),
    );
    expect(
      find.text('Keys · Ready for pickup, collect by Mar 4, 2020 (overdue)'),
      findsOneWidget,
    );
    expect(find.text('Not collected by Mar 4, 2020.'), findsOneWidget);

    await press(tester, 'Put it back on the shelf');
    expect(api.calls, contains('putBackOnShelf(7)'));
    expect(find.text('Back on the shelf'), findsOneWidget);
  });

  testWidgets('a rejected claim can be tried again in person', (tester) async {
    await open(tester, _packet(status: ClaimStatus.rejected));
    expect(find.text('Release'), findsNothing);
    await press(tester, 'Allow another try, in person');
    expect(api.calls, contains('allowRetry(7)'));
    expect(find.text('They can try once more'), findsOneWidget);
  });

  testWidgets('an item with too few features can’t be challenged', (
    tester,
  ) async {
    await open(tester, _packet(unverifiable: true, reportText: ''));
    expect(find.text('Not possible: too few features'), findsOneWidget);
    expect(find.text('(details only)'), findsOneWidget);
  });

  testWidgets('their photos and the AI’s check of them', (tester) async {
    final semantics = tester.ensureSemantics();
    api.sentPhotos = ClaimPhotos(claimant: png, report: png);
    await open(
      tester,
      _packet(
        hasPhoto: true,
        photoCheck: PhotoCheckView(
          status: PhotoCheckStatus.done,
          addedAt: DateTime(2026, 11, 11),
          takenNote: 'Taken Oct 30, before it was found',
          rows: [
            PhotoCheckRow(detail: 'Red lanyard', result: PhotoMatch.matches),
            PhotoCheckRow(detail: 'Brass key', result: PhotoMatch.differs),
            PhotoCheckRow(detail: 'Tag', result: PhotoMatch.cantTell),
          ],
          purged: true,
        ),
      ),
    );

    expect(api.calls, contains('claimPhotos(7)'));
    expect(find.text('Their own photo'), findsOneWidget);
    expect(find.text('On their report'), findsOneWidget);
    expect(find.text('Their photo against the record'), findsOneWidget);
    expect(
      find.text(
        'Added Nov 11, 2026, checked. The photo was deleted under '
        'retention; the results stay.',
      ),
      findsOneWidget,
    );
    expect(find.text('Taken Oct 30, before it was found'), findsOneWidget);
    expect(find.text('Matches'), findsOneWidget);
    expect(find.text('Differs'), findsOneWidget);
    expect(find.text('Can’t tell'), findsOneWidget);

    // A photo opens full size.
    await tester.ensureVisible(find.text('Their own photo'));
    await tester.tap(find.bySemanticsLabel('Their own photo, 1 of 2'));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Their own photo, 1 of 2, full size'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('a photo still being checked says to come back', (
    tester,
  ) async {
    api.sentPhotos = ClaimPhotos();
    await open(
      tester,
      _packet(
        photoCheck: PhotoCheckView(
          status: PhotoCheckStatus.pending,
          addedAt: DateTime(2026, 11, 11),
          takenNote: 'No date in the photo',
          rows: [],
          purged: false,
        ),
      ),
    );
    expect(
      find.text('Being checked. Open the claim again in a minute.'),
      findsOneWidget,
    );
    expect(
      find.text('Their photo was deleted under retention.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed photo check says to decide without it', (
    tester,
  ) async {
    api.fails['claimPhotos'] = Exception('gone');
    await open(
      tester,
      _packet(
        hasPhoto: true,
        photoCheck: PhotoCheckView(
          status: PhotoCheckStatus.failed,
          addedAt: DateTime(2026, 11, 11),
          takenNote: 'No date in the photo',
          rows: [],
          purged: false,
        ),
      ),
    );
    expect(
      find.text('Couldn’t be checked. Decide without it.'),
      findsOneWidget,
    );
  });

  testWidgets('a claim that won’t load says so', (tester) async {
    api.fails['evidencePacket'] = Exception('gone');
    await open(tester, _packet());
    expect(find.text('Couldn’t load this claim.'), findsOneWidget);
  });
}
