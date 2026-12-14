// Fills a demo's desks with found items, and one student's reports and
// claim, through the same API the app uses, so the desks don't open empty
// for the video or for graders. Gemini reads every photo at intake, as it
// would for a real hand-in.
//
//   dart run bin/seed_demo.dart --web <address> --photos <dir>
//       [--accounts <sheet>] [--student <email>]
//       [--students [--claimant <email>] [--seeker <email>]]
//
// <dir> holds one folder of photos per item (deploy/azure/demo-photos.sh
// makes them, metadata stripped). It signs in with the demo accounts sheet
// (deploy/azure/demo-accounts.local.md) and prints no password or token.
//
// What it leaves, in this order:
//   1. the student reports a steel watch lost at the Marino Center, before
//      any desk has one;
//   2. the Marino Center desk logs four items, the Snell Library desk two
//      and the Curry Student Center desk two; when the steel watch is
//      listed, the student's report is flagged as a new match;
//   3. the student reports a black smartwatch, finds it, claims it and
//      answers the questions with no photo of their own: the claim waits
//      in the Marino desk's queue for a person to decide.
//   4. with --students, the video's students: the claimant (priya@) reports
//      the steel watch, claims it and answers, and the Marino desk
//      releases it, so a pickup code waits; the seeker (alex@) reports the
//      wallet and sees it, left for the video to claim.
// The student is one the video does not use (default sam@). Run it again
// and it adds nothing twice: an item is known by its desk and finder's
// note, a report by its words, a claim by its item.
import 'dart:io';

import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'src/demo_common.dart';

typedef _Item = ({
  String key,
  String desk,
  String category,
  String location,
  String note,
});

const _marino = 'marino.desk@findmystuff.test';
const _snell = 'snell.desk@findmystuff.test';
const _curry = 'curry.desk@findmystuff.test';

/// [key] is the photo folder's name.
const _items = <_Item>[
  (
    key: 'smartwatch',
    desk: _marino,
    category: 'Electronics',
    location: 'Weight room, on a bench by the squat racks',
    note: 'A gym member found it on the bench after the evening rush.',
  ),
  (
    key: 'steel-watch',
    desk: _marino,
    category: 'Jewelry',
    location: 'Locker room, on the shelf by the sinks',
    note: 'The cleaning staff found it at closing time.',
  ),
  (
    key: 'laptop-sleeve',
    desk: _marino,
    category: 'Bag/Backpack',
    location: 'Second-floor lounge, under a table',
    note: 'A student handed it in at the front desk.',
  ),
  (
    key: 'wallet',
    desk: _marino,
    category: 'Wallet/Purse',
    location: 'Front entrance, on the floor by the turnstiles',
    note: 'Picked up by the turnstiles during the lunchtime rush.',
  ),
  (
    key: 'airpods',
    desk: _snell,
    category: 'Electronics',
    location: 'Third-floor quiet study, a carrel by the windows',
    note: 'Left open on the carrel; a librarian brought it down.',
  ),
  (
    key: 'bottle',
    desk: _curry,
    category: 'Other',
    location: 'Food court, on a table by the windows',
    note: 'Left on a table after the lunch rush; a student brought it over.',
  ),
  // The two below are Wikimedia Commons photos, CC BY-SA 4.0
  // (docs/PHOTO-CREDITS.md), fetched by deploy/azure/commons-photos.sh.
  (
    key: 'umbrella',
    desk: _snell,
    category: 'Other',
    location: 'Main entrance, in the umbrella stand by the doors',
    note: 'Still in the stand at closing time after a rainy afternoon.',
  ),
  (
    key: 'calculator',
    desk: _curry,
    category: 'Electronics',
    location: 'Second-floor study lounge, under a table',
    note: 'Found after an evening exam-review session, with its cover on.',
  ),
];

const _watchReport =
    'I lost my silver chronograph watch with a metal strap and a black '
    'bezel, in the Marino Center locker room.';
const _smartwatchReport =
    'I lost my black smartwatch with a black sport band at the Marino '
    'Center, probably in the weight room.';

const _claimantReport =
    'I lost my silver Casio Edifice watch with a metal strap, in the '
    'Marino Center locker room.';
const _seekerReport =
    'I lost my brown Puma wallet by the front entrance turnstiles at the '
    'Marino Center.';

var _problems = 0;

void _say(String line) => stdout.writeln(line);

void _problem(String line) {
  _problems++;
  stdout.writeln('PROBLEM  $line');
}

/// The video's students: the claimant has a released claim with a pickup
/// code waiting, the seeker an open report that shows an item, left for
/// the video to claim. Each files one report; nothing is done twice.
Future<void> _videoStudents({
  required String api,
  required Map<String, String> passwords,
  required Client marino,
  required Map<String, AdminItemView> listed,
  required Future<LossReportResult?> Function(
    Client,
    String,
    String,
    String,
    String, {
    bool again,
  })
  reportAs,
  required String claimantEmail,
  required String seekerEmail,
}) async {
  Future<Client?> student(String email) async {
    final c = await signIn(api, passwords, email);
    if (await c.claim.isAdmin()) {
      _problem('$email is staff, not a student');
      return null;
    }
    return c;
  }

  // The claimant: the steel watch, claimed, answered and released.
  final watch = listed['steel-watch'];
  final claimant = await student(claimantEmail);
  if (watch != null && claimant != null) {
    final mine = (await claimant.claim.myClaims())
        .where((c) => c.itemId == watch.id)
        .firstOrNull;
    var claimId = mine?.claimId;
    var status = mine?.status;
    if (mine == null) {
      final found = await reportAs(
        claimant,
        claimantEmail,
        _claimantReport,
        'Jewelry',
        'silver',
        again: true,
      );
      if (found == null || !found.items.any((s) => s.id == watch.id)) {
        _problem('$claimantEmail\'s search did not show the steel watch');
      } else if (watch.unverifiable) {
        _problem('the steel watch has too few details to ask about');
      } else {
        final challenge = await claimant.claim.openClaim(
          found.reportId,
          watch.id,
        );
        final claim = await claimant.claim.answerChallenge(challenge.claimId, [
          for (final q in challenge.questions) ownerAnswer(q, watch),
        ]);
        claimId = challenge.claimId;
        status = claim.status;
        _say(
          '+ $claimantEmail claimed #${watch.id} and answered '
          '${challenge.questions.length} questions: ${status.name}',
        );
      }
    }
    if (claimId != null && status == ClaimStatus.inReview) {
      await marino.admin.release(
        claimId,
        possessionProof: false,
        reason: 'Demo data: the answers match the record.',
      );
      status = ClaimStatus.released;
      _say('+ the Marino desk released #${watch.id} to $claimantEmail');
    }
    final code = (await claimant.claim.myClaims())
        .where((c) => c.claimId == claimId)
        .firstOrNull
        ?.pickupCode;
    if (status == ClaimStatus.released && code != null) {
      _say('= $claimantEmail has a pickup code for #${watch.id}');
    } else if (claimId != null) {
      _problem('$claimantEmail\'s claim is ${status?.name}, not released');
    }
  }

  // The seeker: the wallet, reported and shown, not claimed.
  final wallet = listed['wallet'];
  final seeker = await student(seekerEmail);
  if (wallet != null && seeker != null) {
    final found = await reportAs(
      seeker,
      seekerEmail,
      _seekerReport,
      'Wallet/Purse',
      'brown',
    );
    if (found != null && !found.items.any((s) => s.id == wallet.id)) {
      _problem('$seekerEmail\'s search did not show the wallet');
    }
  }
}

Future<void> main(List<String> argv) async {
  final args = readArgs(argv);
  final web = args['web']?.replaceAll(RegExp(r'/+$'), '');
  final photosDir = args['photos'];
  if (web == null || photosDir == null) {
    stderr.writeln(
      'Usage: seed_demo.dart --web <address> --photos <dir> '
      '[--accounts <sheet>] [--student <email>] [--students '
      '[--claimant <email>] [--seeker <email>]]',
    );
    exit(2);
  }
  final photos = {
    for (final i in _items) i.key: readPhotos('$photosDir/${i.key}'),
  };
  for (final MapEntry(:key, :value) in photos.entries) {
    if (value.length < 3) {
      stderr.writeln(
        '$photosDir/$key needs 3 .jpg photos (deploy/azure/'
        'demo-photos.sh makes them); it has ${value.length}',
      );
      exit(2);
    }
  }
  final passwords = readSheet(File(args['accounts'] ?? defaultSheet));
  final studentEmail = args['student'] ?? 'sam@findmystuff.test';
  final api = await apiOf(web);
  _say('Seeding $web (API $api)');

  final desks = <String, Client>{
    for (final email in {for (final i in _items) i.desk})
      email: await signIn(api, passwords, email),
  };
  final student = await signIn(api, passwords, studentEmail);
  if (await student.claim.isAdmin()) {
    stderr.writeln('$studentEmail is staff; pick a student with --student');
    exit(2);
  }

  /// [email]'s open report in [text]'s words, or a new one. An open one is
  /// searched again only with [again]: searching clears its new-match
  /// flag, which the desk should see.
  Future<LossReportResult?> reportAs(
    Client student,
    String studentEmail,
    String text,
    String category,
    String colour, {
    bool again = false,
  }) async {
    final open = (await student.search.myLossReports())
        .where((r) => r.closedAt == null && r.text == text)
        .firstOrNull;
    if (open != null) {
      _say('= $studentEmail already reported: "$text"');
      return again ? student.search.searchAgain(open.id!) : null;
    }
    try {
      final r = await student.search.fileLossReport(
        text: text,
        fields: [
          LossField(field: LossFieldType.category, value: category, sure: true),
          LossField(field: LossFieldType.colour, value: colour, sure: true),
        ],
      );
      _say('+ $studentEmail reported: "$text" (${r.items.length} shown)');
      return r;
    } on LossReportRejected catch (e) {
      _problem('$studentEmail could not report "$text": ${e.reason}');
      return null;
    }
  }

  Future<LossReportResult?> report(
    String text,
    String category,
    String colour, {
    bool again = false,
  }) => reportAs(student, studentEmail, text, category, colour, again: again);

  // 1. A report from before the item was handed in.
  await report(_watchReport, 'Jewelry', 'silver');

  // 2. The items, each at its desk.
  final ids = <String, int>{};
  for (final i in _items) {
    final desk = desks[i.desk]!;
    final known = (await desk.admin.items(
      'all',
    )).where((v) => v.atMyDesk && v.finderNote == i.note).firstOrNull;
    if (known != null) {
      ids[i.key] = known.id;
      _say('= ${i.key}: already item #${known.id} at ${known.heldAt}');
      continue;
    }
    try {
      ids[i.key] = await desk.intake.submitFound(
        photos: photos[i.key]!,
        category: i.category,
        flags: const [],
        location: i.location,
        intakeMillis: 60000,
        finderNote: i.note,
      );
      _say('+ ${i.key}: logged as item #${ids[i.key]} by ${i.desk}');
    } catch (e) {
      _problem('${i.key}: not logged: ${short(e)}');
    }
  }

  // Gemini reads the photos in the background; wait for each to be listed.
  final listed = <String, AdminItemView>{};
  for (final i in _items) {
    final id = ids[i.key];
    if (id == null) continue;
    final desk = desks[i.desk]!;
    final item = await until(() async {
      final v = await desk.admin.item(id);
      return v.status == ItemStatus.received ? null : v;
    });
    if (item == null) {
      _problem('${i.key} (#$id) was not listed within 5 minutes');
      continue;
    }
    listed[i.key] = item;
    final a = item.analysis;
    _say(
      '  ${i.key} #$id: ${item.status.name} at ${item.heldAt}; Gemini '
      '(${a?.model}) saw ${a?.colours.join(', ')}, brand ${a?.brand}, '
      '${a?.seen.length ?? 0} details'
      '${item.unverifiable ? '; UNVERIFIABLE: the desk must add a detail' : ''}',
    );
  }

  // 3. The smartwatch's owner reports it, finds it and claims it.
  final watch = listed['smartwatch'];
  final found = await report(
    _smartwatchReport,
    'Electronics',
    'black',
    again: true,
  );
  if (watch != null && found != null) {
    final mine = (await student.claim.myClaims())
        .where((c) => c.itemId == watch.id)
        .firstOrNull;
    if (mine != null) {
      _say('= $studentEmail already claims #${watch.id}: ${mine.status.name}');
    } else if (!found.items.any((s) => s.id == watch.id)) {
      _problem('the search did not show the smartwatch #${watch.id}');
    } else if (watch.unverifiable) {
      _problem('the smartwatch has too few details to ask about');
    } else {
      final challenge = await student.claim.openClaim(found.reportId, watch.id);
      final claim = await student.claim.answerChallenge(challenge.claimId, [
        for (final q in challenge.questions) ownerAnswer(q, watch),
      ]);
      _say(
        '+ $studentEmail claimed #${watch.id}, answered '
        '${challenge.questions.length} questions with no photo: '
        '${claim.status.name} (${claim.message})',
      );
      if (claim.status != ClaimStatus.inReview) {
        _problem('the claim did not reach the desk: ${claim.status.name}');
      }
    }
  }

  // 4. With --students, the video's students have something to show.
  if (args.containsKey('students')) {
    await _videoStudents(
      api: api,
      passwords: passwords,
      marino: desks[_marino]!,
      listed: listed,
      reportAs: reportAs,
      claimantEmail: args['claimant'] ?? 'priya@findmystuff.test',
      seekerEmail: args['seeker'] ?? 'alex@findmystuff.test',
    );
  }

  // What each desk now shows.
  for (final MapEntry(key: email, value: desk) in desks.entries) {
    final o = await desk.admin.overview();
    final items = (await desk.admin.items('all')).where((v) => v.atMyDesk);
    _say(
      '$email: ${items.length} items at the desk; '
      '${(await desk.admin.claimQueue()).length} claims waiting; '
      '${(await desk.admin.openReports()).length} open reports '
      '(${o.reportsWithNewMatches} with a new match)',
    );
  }
  _say(
    _problems == 0
        ? 'SEEDED: the demo data is in place'
        : 'SEEDED WITH $_problems PROBLEMS (above)',
  );
  exit(_problems == 0 ? 0 : 1);
}
