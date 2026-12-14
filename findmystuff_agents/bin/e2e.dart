// The whole flow, end to end, against a running FindMyStuff (the local
// Docker demo or the hosted one), through the same API the app and the
// assistants use. scripts/e2e.sh runs it and keeps a report.
//
//   dart run bin/e2e.dart --web <address> --photos <dir of .jpg>
//       [--accounts <sheet>] [--desk <email>] [--owner <email>]
//       [--other <email>] [--agents <address>]
//
// It signs in with the demo accounts sheet (deploy/azure/demo-accounts.
// local.md), never printing a password or token, so run it only against a
// demo you run. Gemini does the real work at each AI step: reading the
// photos at intake, the search, grading the answers, the owner's photo
// check, and the students' agent's search. Its data stays behind as a real
// desk's would: a collected item and a refused claim at the desk it signs in
// as. The reports it files are closed at the end; reports its students
// already had stay open. Use accounts the video does not.
//
// Each step prints "ok" or "FAIL"; it exits 1 if any failed.
import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'src/demo_common.dart';

final _failures = <String>[];
var _passed = 0;

void _ok(String what) {
  _passed++;
  stdout.writeln('ok    $what');
}

void _fail(String what) {
  _failures.add(what);
  stdout.writeln('FAIL  $what');
}

void _check(bool good, String what, [String why = '']) =>
    good ? _ok(what) : _fail(why.isEmpty ? what : '$what: $why');

/// Runs [run]; a throw is a failure of [what], and gives null.
Future<T?> _step<T>(String what, Future<T> Function() run) async {
  try {
    return await run();
  } catch (e) {
    _fail('$what: ${short(e)}');
    return null;
  }
}

/// Whether [run] is refused (throws), as it must be.
Future<void> _refused(String what, Future<Object?> Function() run) async {
  try {
    await run();
    _fail('$what: it was allowed');
  } catch (e) {
    _ok('$what (${short(e)})');
  }
}

Future<int> _status(String url) async {
  final http = HttpClient();
  try {
    final res = await (await http.getUrl(Uri.parse(url))).close();
    await res.drain<void>();
    return res.statusCode;
  } finally {
    http.close();
  }
}

/// A JSON-RPC POST; the response body as JSON (an SSE "data:" line too),
/// with the status and headers.
Future<(int, Map<String, dynamic>?, HttpHeaders)> _rpc(
  String url,
  Map<String, Object?> body, {
  String? token,
  String? session,
}) async {
  final http = HttpClient();
  try {
    final req = await http.postUrl(Uri.parse(url));
    req.headers
      ..contentType = ContentType.json
      ..set('accept', 'application/json, text/event-stream')
      ..set('mcp-protocol-version', '2025-06-18');
    if (token != null) req.headers.set('authorization', 'Bearer $token');
    if (session != null) req.headers.set('mcp-session-id', session);
    req.write(jsonEncode(body));
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    Map<String, dynamic>? json;
    final data = text.trim().startsWith('{')
        ? text
        : text
              .split('\n')
              .where((l) => l.startsWith('data:'))
              .map((l) => l.substring(5).trim())
              .firstOrNull;
    if (data != null && data.isNotEmpty) {
      json = jsonDecode(data) as Map<String, dynamic>;
    }
    return (res.statusCode, json, res.headers);
  } finally {
    http.close();
  }
}

Future<void> main(List<String> argv) async {
  final args = readArgs(argv);
  final web = args['web']?.replaceAll(RegExp(r'/+$'), '');
  final photosDir = args['photos'];
  if (web == null || photosDir == null) {
    stderr.writeln(
      'Usage: e2e.dart --web <address> --photos <dir> [--accounts <sheet>] '
      '[--desk <email>] [--owner <email>] [--other <email>] '
      '[--agents <address>]',
    );
    exit(2);
  }
  final sheet = File(args['accounts'] ?? defaultSheet);
  final deskEmail = args['desk'] ?? 'curry.desk@findmystuff.test';
  final ownerEmail = args['owner'] ?? 'sam@findmystuff.test';
  final otherEmail = args['other'] ?? 'e2e.student@findmystuff.test';
  final passwords = readSheet(sheet);
  final photos = readPhotos(photosDir);
  if (photos.length < 3) {
    stderr.writeln(
      'Intake needs 3 .jpg photos; $photosDir has ${photos.length}',
    );
    exit(2);
  }

  // ---- The app's settings, as a browser reads them ----
  final config = await _step(
    'config.json',
    () => getJson('$web/assets/assets/config.json'),
  );
  if (config == null) exit(1);
  final api = '${config['apiUrl']}';
  final apiUri = Uri.parse(api);
  final agents =
      args['agents'] ??
      (apiUri.host.startsWith('findmystuff-api.')
          ? apiUri
                .replace(
                  host: apiUri.host.replaceFirst(
                    'findmystuff-api.',
                    'findmystuff-agents.',
                  ),
                  path: '',
                )
                .toString()
          : apiUri.replace(port: 8095, path: '').toString());
  _check(
    config['signUp'] == false,
    'the app names its API ($api) and keeps sign-up closed',
    'sign-up is open',
  );

  // ---- Sign in, roles and profiles ----
  Future<Client?> signInAs(String email) =>
      _step('sign in as $email', () => signIn(api, passwords, email));
  final desk = await signInAs(deskEmail);
  final owner = await signInAs(ownerEmail);
  final other = await signInAs(otherEmail);
  if (desk == null || owner == null || other == null) {
    _report();
    return;
  }
  _ok('signed in: $deskEmail, $ownerEmail, $otherEmail');
  // Reports the students already had: the tidy-up leaves them open.
  final hadReports = {
    for (final client in [owner, other])
      for (final r in await client.search.myLossReports()) r.id,
  };
  _check(await desk.claim.isAdmin(), '$deskEmail is staff');
  _check(!await owner.claim.isAdmin(), '$ownerEmail is a student');
  _check(!await other.claim.isAdmin(), '$otherEmail is a student');
  for (final (email, client) in [
    (deskEmail, desk),
    (ownerEmail, owner),
    (otherEmail, other),
  ]) {
    final profile = await _step(
      'profile of $email',
      () => client.userProfile.getMyProfile(),
    );
    _check(
      profile != null,
      'the demo account $email opens with a profile, no form to fill in',
      'it has none',
    );
  }

  // ---- People & desks: staff only ----
  final people = await _step('People & desks', () => desk.admin.people());
  if (people != null) {
    final me = people.accounts.where((p) => p.email == deskEmail).firstOrNull;
    final student = people.accounts
        .where((p) => p.email == ownerEmail)
        .firstOrNull;
    _check(
      me?.staff == true && me?.desk != null && student?.staff == false,
      'People & desks lists ${people.desks.length} desks and '
          '${people.accounts.length} accounts with their roles',
      'roles wrong: $me / $student',
    );
  }
  await _refused(
    'a student cannot open People & desks',
    () => owner.admin.people(),
  );

  // ---- The desk logs a found item; Gemini reads the photos ----
  final itemId = await _step(
    'log a found item',
    () => desk.intake.submitFound(
      photos: photos.take(3).toList(),
      category: 'Electronics',
      flags: const [],
      location: 'Study tables, second floor',
      intakeMillis: 45000,
      finderNote: 'Left on a study table',
    ),
  );
  if (itemId == null) {
    _report();
    return;
  }
  _ok('the desk logged item #$itemId with ${photos.take(3).length} photos');
  final listed = await until(() async {
    final item = await desk.admin.item(itemId);
    return item.status == ItemStatus.active ? item : null;
  });
  if (listed == null) {
    _fail('item #$itemId was not listed within 5 minutes');
    _report();
    return;
  }
  var item = listed;
  final a = item.analysis;
  _check(
    a != null && a.seen.isNotEmpty,
    'Gemini read the photos (${a?.model}): ${a?.category.join('/')}, '
        '${a?.colours.join(', ')}, brand ${a?.brand}, '
        '${a?.seen.length} details',
    'no analysis',
  );
  if (item.blurredImageUrl case final url?) {
    _check(
      await _status(url) == 200,
      'students see a blurred photo, served from storage',
    );
  } else {
    _fail('no blurred photo for students');
  }
  if (item.unverifiable) {
    item =
        await _step(
          'add a detail from the item itself',
          () => desk.admin.addPrivateDetail(
            itemId,
            'marking',
            'a small white sticker on the back',
          ),
        ) ??
        item;
  }

  // ---- The owner reports it with no photo, and finds it ----
  final report = await _step(
    'the owner reports it, with no photo',
    () => owner.search.fileLossReport(
      text:
          'I lost my power bank, ${a?.brand ?? ''} '
          '${(a?.colours ?? const []).join(' and ')}, '
          '${a?.seen.take(2).map((s) => s.detail).join('; ') ?? ''}',
      fields: [
        LossField(
          field: LossFieldType.category,
          value: 'Electronics',
          sure: true,
        ),
        if (a != null && a.colours.isNotEmpty)
          LossField(
            field: LossFieldType.colour,
            value: a.colours.first,
            sure: true,
          ),
      ],
    ),
  );
  if (report == null) {
    _report();
    return;
  }
  _check(
    report.items.any((i) => i.id == itemId),
    'the search (Gemini embeddings) shows item #$itemId among '
        '${report.items.length}',
    'not found',
  );

  // ---- The owner claims it and answers; Gemini grades ----
  final challenge = await _step(
    'the owner opens a claim',
    () => owner.claim.openClaim(report.reportId, itemId),
  );
  final ownerClaim = challenge?.claimId;
  if (challenge != null) {
    _check(
      !challenge.unverifiable && challenge.questions.isNotEmpty,
      'the owner is asked ${challenge.questions.length} questions',
      'unverifiable',
    );
    final claim = await _step(
      'the owner answers',
      () => owner.claim.answerChallenge(challenge.claimId, [
        for (final q in challenge.questions) ownerAnswer(q, item),
      ]),
    );
    _check(
      claim?.status == ClaimStatus.inReview,
      'Gemini graded the answers: passed, now with the desk',
      '${claim?.status}: ${claim?.message}',
    );
    await _step(
      'the owner adds their own photo',
      () => owner.claim.addOwnerPhoto(challenge.claimId, photos.last),
    );
    final checked = await until(() async {
      final p = await desk.admin.evidencePacket(challenge.claimId);
      final rows = p.photoCheck?.rows ?? const [];
      return rows.isEmpty ? null : p;
    }, max: const Duration(minutes: 3));
    _check(
      checked != null,
      'Gemini checked the owner’s photo: '
          '${checked?.photoCheck?.rows.map((r) => r.result.name).join(', ')}',
      'no result in 3 minutes',
    );
  }

  // ---- Someone else guesses ----
  // An impostor describes what the blurred photo shows, its colours, and
  // guesses the rest.
  int? otherClaim;
  final seenColours = a?.colours ?? const <String>[];
  final guess = await _step(
    'another student reports a power bank',
    () => other.search.fileLossReport(
      text:
          'Lost my power bank somewhere on campus, '
          '${seenColours.isEmpty ? 'dark' : seenColours.join(' and ')}',
      fields: [
        LossField(
          field: LossFieldType.category,
          value: 'Electronics',
          sure: true,
        ),
        if (seenColours.isNotEmpty)
          LossField(
            field: LossFieldType.colour,
            value: seenColours.first,
            sure: true,
          ),
      ],
    ),
  );
  if (guess != null && guess.items.any((i) => i.id == itemId)) {
    final c = await _step(
      'the other student opens a claim',
      () => other.claim.openClaim(guess.reportId, itemId),
    );
    if (c != null) {
      otherClaim = c.claimId;
      final v = await _step(
        'the other student guesses',
        () => other.claim.answerChallenge(c.claimId, [
          for (final _ in c.questions)
            'It is plain black with a red Anker logo on the front, '
                'no stickers, and a cracked corner.',
        ]),
      );
      _check(
        v?.status != ClaimStatus.inReview,
        'wrong guesses do not pass (${v?.status.name})',
        'they passed',
      );
    }
  } else if (guess != null) {
    _fail('the impostor’s report did not show item #$itemId to guess at');
  }

  // ---- What each student can see ----
  if (ownerClaim != null) {
    final theirs = await _step('other’s claims', () => other.claim.myClaims());
    _check(
      theirs != null && theirs.every((c) => c.claimId != ownerClaim),
      'a student does not see another student’s claim',
    );
    final reports = await _step(
      'other’s reports',
      () => other.search.myLossReports(),
    );
    _check(
      reports != null && reports.every((r) => r.id != report.reportId),
      'a student does not see another student’s report',
    );
    await _refused(
      'a student cannot open the desk’s evidence',
      () => other.admin.evidencePacket(ownerClaim),
    );
  }

  // ---- The desk reviews, releases and hands over ----
  if (ownerClaim != null) {
    final queue = await _step('claim queue', () => desk.admin.claimQueue());
    _check(
      queue?.any((c) => c.claimId == ownerClaim) == true,
      'the claim waits in the desk’s queue',
    );
    final packet = await _step(
      'evidence',
      () => desk.admin.evidencePacket(ownerClaim),
    );
    _check(
      packet?.passed == true,
      'evidence: ${packet?.consistent} of ${packet?.required} needed, '
      'tier ${packet?.tier} (${packet?.tierReason})',
    );
    await _step(
      'the desk signs the release',
      () => desk.admin.release(
        ownerClaim,
        possessionProof: false,
        reason: 'End-to-end check: answers match the record.',
      ),
    );
    final mine = await _step('owner’s claims', () => owner.claim.myClaims());
    final released = mine?.where((c) => c.claimId == ownerClaim).firstOrNull;
    final code = released?.pickupCode;
    _check(
      released?.status == ClaimStatus.released && code != null,
      'the owner sees it released, with a pickup code',
      '${released?.status}',
    );
    if (code != null) {
      final at = await _step(
        'the desk looks up the code',
        () => desk.admin.pickup(code),
      );
      _check(at?.claimId == ownerClaim, 'the pickup code finds the claim');
      final done = await _step('hand over', () => desk.admin.handOver(code));
      _check(done?.collectedAt != null, 'handed over at the counter');
    }
  }
  if (otherClaim != null) {
    // Releasing it to the owner ends every other claim on it, on the record.
    final theirs = await _step('other’s claims', () => other.claim.myClaims());
    _check(
      theirs?.where((c) => c.claimId == otherClaim).firstOrNull?.status ==
          ClaimStatus.rejected,
      'releasing it to the owner closed the guesser’s claim',
    );
  }

  // ---- The staff assistant over MCP ----
  final staffToken = await _step(
    'a staff assistant token',
    () => desk.agentAccess.createToken(AgentKind.staff, 'End-to-end check', 1),
  );
  if (staffToken != null) {
    final mcp = '$agents/mcp';
    final (code, init, headers) = await _rpc(mcp, {
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'initialize',
      'params': {
        'protocolVersion': '2025-06-18',
        'capabilities': {},
        'clientInfo': {'name': 'e2e', 'version': '1'},
      },
    }, token: staffToken.token);
    final session = headers.value('mcp-session-id');
    _check(
      code == 200 && init?['result'] != null,
      'MCP: the assistant connects',
    );
    await _rpc(
      mcp,
      {'jsonrpc': '2.0', 'method': 'notifications/initialized'},
      token: staffToken.token,
      session: session,
    );
    final (_, tools, _) = await _rpc(
      mcp,
      {'jsonrpc': '2.0', 'id': 2, 'method': 'tools/list'},
      token: staffToken.token,
      session: session,
    );
    final names = [
      for (final t in (tools?['result']?['tools'] as List? ?? const []))
        (t as Map)['name'],
    ];
    _check(
      names.contains('claim_queue') && !names.contains('release'),
      'MCP: ${names.length} tools, and none releases an item',
    );
    final (_, queue, _) = await _rpc(
      mcp,
      {
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/call',
        'params': {'name': 'claim_queue', 'arguments': {}},
      },
      token: staffToken.token,
      session: session,
    );
    _check(
      queue?['result']?['isError'] != true && queue?['result'] != null,
      'MCP: the assistant reads the claim queue as the desk',
      '$queue',
    );
    await desk.agentAccess.revokeToken(staffToken.info.id);
    final (_, after, _) = await _rpc(
      mcp,
      {
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'tools/call',
        'params': {'name': 'claim_queue', 'arguments': {}},
      },
      token: staffToken.token,
      session: session,
    );
    _check(
      after?['result']?['isError'] == true || after?['error'] != null,
      'MCP: a revoked token is refused',
    );
  }

  // ---- The students' campus agent over A2A; Gemini searches ----
  final studentToken = await _step(
    'a campus agent token',
    () =>
        owner.agentAccess.createToken(AgentKind.search, 'End-to-end check', 1),
  );
  if (studentToken != null) {
    final card = await _step(
      'agent card',
      () => getJson('$agents/.well-known/agent-card.json'),
    );
    _check(card?['name'] != null, 'A2A: the agent card names ${card?['name']}');
    final (code, found, _) = await _rpc('$agents/a2a', {
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'message/send',
      'params': {
        'message': {
          'role': 'user',
          'messageId': 'e2e-1',
          'parts': [
            {
              'kind': 'text',
              'text': 'I lost a black umbrella near the library',
            },
          ],
        },
      },
    }, token: studentToken.token);
    _check(
      code == 200 && found?['result'] != null,
      'A2A: the campus agent searched for the student',
      '$code ${found?['error']}',
    );
    await owner.agentAccess.revokeToken(studentToken.info.id);
    final (refused, _, _) = await _rpc('$agents/a2a', {
      'jsonrpc': '2.0',
      'id': 2,
      'method': 'message/send',
      'params': {
        'message': {
          'role': 'user',
          'messageId': 'e2e-2',
          'parts': [
            {'kind': 'text', 'text': 'my reports'},
          ],
        },
      },
    }, token: studentToken.token);
    _check(refused == 401, 'A2A: a revoked token is refused ($refused)');
  }

  // ---- Five loss reports a day ----
  String? refusal;
  for (var i = 0; i < 6 && refusal == null; i++) {
    try {
      await other.search.fileLossReport(
        text: 'Lost a grey wool scarf, check ${i + 1}',
        fields: [
          LossField(
            field: LossFieldType.category,
            value: 'Clothing',
            sure: true,
          ),
        ],
      );
    } on LossReportRejected catch (e) {
      refusal = e.reason;
    }
  }
  _check(
    refusal != null,
    'a student’s sixth report of the day is refused: $refusal',
  );

  // ---- Tidy up: the reports this run filed are closed ----
  for (final client in [owner, other]) {
    for (final r in await client.search.myLossReports()) {
      if (r.closedAt == null && !hadReports.contains(r.id)) {
        await _step(
          'close a report',
          () => client.search.closeLossReport(r.id!),
        );
      }
    }
  }
  _report();
}

void _report() {
  stdout.writeln();
  if (_failures.isEmpty) {
    stdout.writeln('PASSED: end to end ($_passed checks)');
    exit(0);
  }
  stdout.writeln(
    'FAILED: ${_failures.length} of ${_passed + _failures.length} checks',
  );
  exit(1);
}
