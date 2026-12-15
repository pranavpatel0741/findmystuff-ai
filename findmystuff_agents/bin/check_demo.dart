// Checks a running FindMyStuff demo, the local Docker one or the hosted
// one, against docs/DEMO-ACCOUNTS.md. It only reads: it changes no data
// and calls no model, so it costs nothing and can run as often as you like.
// scripts/check_demo.sh runs it and keeps a report.
//
//   dart run bin/check_demo.dart --web <address> [--accounts <sheet>]
//
// <sheet> lists the accounts and their passwords. Either the local sheet,
// deploy/azure/demo-accounts.local.md (deploy/local/up.sh and
// deploy/azure/setup.sh make it), or the grader's private copy from the
// submission. No password or token is printed.
//
// It checks, in order:
//   1. every account in the sheet signs in, with the role the sheet gives;
//   2. People & desks: the three desks, each desk account at its own desk,
//      and the students as students;
//   3. a student is refused the desk's pages: People & desks, the item list
//      with sealed details, and a claim's evidence;
//   4. the demo data, if a desk has any: each demo item at its desk, and
//      the students' reports and claims the seeder leaves. A demo with no
//      demo items yet (a fresh local one, or one whose server has no
//      Gemini key) skips this part and says how to fill it.
//
// Each line is "ok", "FAIL" or "skip"; it exits 1 if any line failed.
import 'dart:io';

import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'src/demo_common.dart';
import 'src/demo_data.dart';

var _passed = 0;
var _failed = 0;
var _skipped = 0;

void _ok(String what) {
  _passed++;
  stdout.writeln('ok    $what');
}

void _fail(String what) {
  _failed++;
  stdout.writeln('FAIL  $what');
}

void _skip(String what) {
  _skipped++;
  stdout.writeln('skip  $what');
}

void _check(bool good, String what, [String why = '']) =>
    good ? _ok(what) : _fail(why.isEmpty ? what : '$what: $why');

/// Whether [run] is refused, as a student's call to a desk's page must be.
Future<bool> _refused(Future<Object?> Function() run) async {
  try {
    await run();
    return false;
  } catch (_) {
    return true;
  }
}

Future<void> main(List<String> argv) async {
  final args = readArgs(argv);
  final web = args['web']?.replaceAll(RegExp(r'/+$'), '');
  if (web == null || web.isEmpty) {
    stderr.writeln(
      'Usage: check_demo.dart --web <address> [--accounts <sheet>]',
    );
    exit(2);
  }
  final sheet = File(args['accounts'] ?? defaultSheet);
  if (!sheet.existsSync()) {
    stderr.writeln(
      'No accounts sheet at ${sheet.path}. deploy/local/up.sh makes one '
      'for the local demo; for the hosted demo, pass the grader\'s copy '
      'with --accounts.',
    );
    exit(2);
  }
  final passwords = readSheet(sheet);
  final staffBySheet = readStaff(sheet);
  if (passwords.isEmpty) {
    stderr.writeln('${sheet.path} lists no accounts.');
    exit(2);
  }
  final api = await apiOf(web);
  stdout.writeln(
    'Checking $web (API $api) with ${passwords.length} accounts; '
    'this changes nothing.',
  );

  // 1. Every account signs in, with its role.
  final clients = <String, Client>{};
  for (final email in passwords.keys) {
    try {
      final c = await signIn(api, passwords, email);
      final staff = await c.claim.isAdmin();
      final want = staffBySheet[email] ?? false;
      _check(
        staff == want,
        '$email signs in as ${want ? 'staff' : 'a student'}',
        'it is ${staff ? 'staff' : 'a student'}',
      );
      clients[email] = c;
    } catch (e) {
      _fail('$email signs in: ${short(e)}');
    }
  }
  final staff = [
    for (final e in clients.keys)
      if (staffBySheet[e] ?? false) e,
  ];
  final students = [
    for (final e in clients.keys)
      if (!(staffBySheet[e] ?? false)) e,
  ];

  // 2. People & desks, as staff see it.
  if (staff.isEmpty) {
    _skip('People & desks: no staff account in the sheet');
  } else {
    final desk =
        clients[deskNames.keys.firstWhere(
          clients.containsKey,
          orElse: () => staff.first,
        )]!;
    try {
      final people = await desk.admin.people();
      final names = {for (final d in people.desks) d.name};
      final byEmail = {
        for (final p in people.accounts) p.email.toLowerCase(): p,
      };
      _check(
        deskNames.values.every(names.contains),
        'People & desks lists the three demo desks',
        'it lists ${names.join(', ')}',
      );
      for (final MapEntry(key: email, value: name) in deskNames.entries) {
        final p = byEmail[email];
        if (p == null) {
          if (!people.more) _fail('People & desks lists $email');
          continue;
        }
        _check(
          p.staff && p.desk == name,
          '$email is staff at $name',
          'listed as ${p.staff ? 'staff' : 'a student'} at ${p.desk}',
        );
      }
      for (final email in students) {
        final p = byEmail[email];
        if (p != null) _check(!p.staff, '$email is listed as a student');
      }
    } catch (e) {
      _fail('People & desks opens for staff: ${short(e)}');
    }
  }

  // 3. What a student is refused.
  if (students.isEmpty) {
    _skip('a student\'s limits: no student account in the sheet');
  } else {
    final student = clients[students.first]!;
    _check(
      await _refused(() => student.admin.people()),
      'a student is refused People & desks',
    );
    _check(
      await _refused(() => student.admin.items('all')),
      'a student is refused the desk\'s item list with its sealed details',
    );
  }

  // 4. The demo data.
  final found = <String, AdminItemView>{};
  for (final i in demoItems) {
    final desk = clients[i.desk];
    if (desk == null) continue;
    try {
      final v = (await desk.admin.items(
        'all',
      )).where((v) => v.atMyDesk && v.finderNote == i.note).firstOrNull;
      if (v != null) found[i.key] = v;
    } catch (e) {
      _fail('${i.desk}\'s items: ${short(e)}');
    }
  }
  if (found.isEmpty) {
    _skip(
      'the demo data: no demo items at any desk yet. Fill the desks with '
      'findmystuff_agents/bin/seed_demo.dart (deploy/README.md, "Demo '
      'items"); it needs a Gemini key on the server, as a real hand-in does',
    );
  } else {
    for (final i in demoItems) {
      final v = found[i.key];
      if (!clients.containsKey(i.desk)) {
        _skip('${i.key}: ${i.desk} is not in the sheet');
      } else if (v == null) {
        _fail('${i.key} is at ${deskNames[i.desk]}');
      } else {
        _ok(
          '${i.key} is item #${v.id} at ${v.heldAt}, ${v.status.name}'
          '${v.unverifiable ? '; unverifiable until the desk adds a detail' : ''}',
        );
      }
    }
    await _students(clients, found);
  }

  stdout.writeln(
    '\n${_failed == 0 ? 'PASSED' : 'FAILED'}: $_passed ok, $_failed failed, '
    '$_skipped skipped',
  );
  exit(_failed == 0 ? 0 : 1);
}

/// The students' reports and claims the seeder leaves, where they exist.
Future<void> _students(
  Map<String, Client> clients,
  Map<String, AdminItemView> found,
) async {
  Future<void> openReport(String email, String text, String what) async {
    final c = clients[email];
    if (c == null) return _skip('$what: $email is not in the sheet');
    final open = (await c.search.myLossReports()).any(
      (r) => r.closedAt == null && r.text == text,
    );
    open ? _ok(what) : _skip('$what: not filed on this demo');
  }

  await openReport(
    reportingStudent,
    watchReport,
    '$reportingStudent has an open report for a silver chronograph watch',
  );
  await openReport(
    seekerStudent,
    seekerReport,
    '$seekerStudent has an open report for the brown wallet, not claimed',
  );

  final smartwatch = found['smartwatch'];
  final sam = clients[reportingStudent];
  if (smartwatch != null && sam != null) {
    final claim = (await sam.claim.myClaims())
        .where((c) => c.itemId == smartwatch.id)
        .firstOrNull;
    claim == null
        ? _skip('$reportingStudent\'s claim on the smartwatch: not made here')
        : _ok(
            '$reportingStudent claims the smartwatch #${smartwatch.id}: '
            '${claim.status.name}',
          );
  }

  final watch = found['steel-watch'];
  final priya = clients[claimantStudent];
  if (watch == null || priya == null) return;
  final claim = (await priya.claim.myClaims())
      .where((c) => c.itemId == watch.id)
      .firstOrNull;
  if (claim == null) {
    return _skip(
      '$claimantStudent\'s claim on the steel watch: not made here '
      '(seed_demo.dart --students makes it)',
    );
  }
  _check(
    claim.status == ClaimStatus.released && claim.pickupCode != null,
    '$claimantStudent\'s claim on the steel watch #${watch.id} is released, '
        'with a pickup code waiting',
    'it is ${claim.status.name}',
  );
  final other = clients[seekerStudent];
  if (other != null) {
    _check(
      await _refused(() => other.admin.evidencePacket(claim.claimId)),
      'another student is refused the evidence for '
      '$claimantStudent\'s claim',
    );
    _check(
      !(await other.claim.myClaims()).any((c) => c.claimId == claim.claimId),
      'another student does not see $claimantStudent\'s claim',
    );
  }
}
