// Gate G1, honesty: the numbers and commands the docs state must match the
// records they come from. Run from the repository root, with no packages:
//
//   dart scripts/check_claims.dart [--tests server=N,agents=N,app=N]
//
// Checks:
// - every line of the README, the technical write-up moved out of it
//   (docs/TECHNICAL.md) and the docs below that links a saved eval
//   result or recording and states "N of M" agrees with that file: its
//   pass count, or a count its per-case rows give (false accepts, false
//   rejects, injections leaked; reports that showed only the owner's item
//   or a lookalike of it, ranked it first or in the top three, or, without
//   the owner's item, showed nothing or its twin; claims passed under the
//   current rule or rule 1, and claims with nothing to ask; for the photo
//   comparison, per search mode, the owner's item first, in the top three
//   or shown, and, without it, nothing shown or the twin shown or first);
// - every command in frictional-run.json is the README line it cites;
// - with --tests, the README's expected offline test counts are the counts
//   that just ran (scripts/verify.sh passes them in after gate G3);
// - AGENTS.md, docs/findmystuff.card.md and scripts/verify.sh list the same
//   gates (their "Gates:" lines are identical);
// - every recording names a live run report that exists.
//
// Prints one line per claim and exits 1 if any is wrong.

import 'dart:convert';
import 'dart:io';

const _server = 'lost_and_found_server';
const _docs = [
  'README.md',
  'AGENTS.md',
  'docs/findmystuff.card.md',
  'docs/HONEST_RUN.md',
  'docs/ATTESTATION.md',
  'docs/portfolio/case-study.md',
  'docs/TECHNICAL.md',
];
const _gateFiles = [
  'AGENTS.md',
  'docs/findmystuff.card.md',
  'scripts/verify.sh',
];

var _checked = 0;
final _failures = <String>[];

void _claim(String what, String? problem) {
  _checked++;
  if (problem == null) {
    stdout.writeln('ok    $what');
  } else {
    _failures.add(what);
    stdout.writeln('FAIL  $what: $problem');
  }
}

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Passed and total over every skill in a saved eval report.
(int, int) _counts(Map<String, dynamic> report) {
  var passed = 0, total = 0;
  for (final s in (report['skills'] as Map<String, dynamic>).values) {
    passed += (s as Map<String, dynamic>)['passed'] as int;
    total += s['total'] as int;
  }
  return (passed, total);
}

/// Every "N of M" a saved report backs: its pass count, and what its
/// per-case rows count.
Set<String> _figures(Map<String, dynamic> report) {
  final (passed, total) = _counts(report);
  final rows = [
    for (final c in report['cases'] as List? ?? const [])
      c as Map<String, dynamic>,
  ];
  String of(Iterable<Object?> part, Iterable<Object?> whole) =>
      '${part.length} of ${whole.length}';
  final shouldNot = rows.where(
    (r) => r['expect'] != null && r['expect'] != 'consistent',
  );
  final should = rows.where((r) => r['expect'] == 'consistent');
  final injections = rows.where((r) => r['injection'] == true);
  final reports = rows.where((r) => r['kept'] != null);
  final notHeld = rows.where((r) => r['held'] == false);
  final withTwin = notHeld.where((r) => r['twin'] != null);
  final claims = rows.where((r) => r['who'] != null);
  int? rank(Map<String, dynamic> r) => r['rank'] as int?;
  return {
    '$passed of $total',
    if (rows.any((r) => r['expect'] != null)) ...[
      of(shouldNot.where((r) => r['got'] == 'consistent'), shouldNot),
      of(should.where((r) => r['got'] != 'consistent'), should),
      of(injections.where((r) => r['ok'] != true), injections),
    ],
    if (reports.isNotEmpty) ...[
      of(reports.where((r) => r['kept'] == true && r['shown'] == 1), reports),
      of(reports.where((r) => (r['lookalikes'] as int? ?? 0) > 0), reports),
      of(reports.where((r) => rank(r) == 1), reports),
      of(reports.where((r) => (rank(r) ?? 4) <= 3), reports),
    ],
    if (notHeld.isNotEmpty) ...[
      of(notHeld.where((r) => r['shown'] == 0), notHeld),
      of(withTwin.where((r) => r['twin'] == true), withTwin),
      of(withTwin.where((r) => r['twinRank'] == 1), withTwin),
    ],
    // The photo comparison: the same counts within each search mode.
    for (final mode in {
      for (final r in rows)
        if (r['mode'] != null) r['mode'],
    })
      ..._photoFigures([
        for (final r in rows)
          if (r['mode'] == mode) r,
      ]),
    if (claims.isNotEmpty) ...[
      of(claims.where((r) => r['required'] == 0), claims),
      for (final who in {for (final c in claims) c['who']})
        for (final key in ['passed', 'passedUnderRule1'])
          if (claims.any((r) => r.containsKey(key)))
            of(
              claims.where((r) => r['who'] == who && r[key] == true),
              claims.where((r) => r['who'] == who && r['required'] != 0),
            ),
    ],
  };
}

/// The photo comparison's counts within one search mode: the owner's item
/// first, in the top three or shown; without it, nothing shown, or its twin
/// shown or first.
List<String> _photoFigures(List<Map<String, dynamic>> rows) {
  String of(Iterable<Object?> part, Iterable<Object?> whole) =>
      '${part.length} of ${whole.length}';
  int? rank(Map<String, dynamic> r) => r['rank'] as int?;
  final held = rows.where((r) => r['pass'] == 'held');
  final away = rows.where((r) => r['pass'] != 'held');
  final withTwin = away.where((r) => r.containsKey('twin'));
  return [
    of(held.where((r) => rank(r) == 1), held),
    of(held.where((r) => (rank(r) ?? 4) <= 3), held),
    of(held.where((r) => r['kept'] == true), held),
    of(away.where((r) => r['shown'] == 0), away),
    of(withTwin.where((r) => r['twin'] == true), withTwin),
    of(withTwin.where((r) => r['twinRank'] == 1), withTwin),
  ];
}

final _nOfM = RegExp(r'(?<![\d.,])(\d+) of (\d+)');

void _evalFigures(String doc, List<String> lines) {
  final link = RegExp(
    '($_server/eval/(?:results|recordings)/[A-Za-z0-9._-]+\\.json)',
  );
  // Every "N of M" on a line that links a saved result must be a figure
  // of one of the results linked on that line.
  for (final (i, line) in lines.indexed) {
    final files = {for (final m in link.allMatches(line)) m.group(1)!};
    final stated = _nOfM.allMatches(line).toList();
    if (files.isEmpty || stated.isEmpty) continue;
    final figures = <String>{};
    final read = <String>[];
    String? problem;
    for (final file in files) {
      if (!File(file).existsSync()) {
        problem = '${file.split('/').last}: no such file';
        break;
      }
      var report = _json(file);
      if (file.contains('/recordings/')) {
        final live = (report['about'] as Map<String, dynamic>)['liveReport'];
        if (live is! String || !File('$_server/$live').existsSync()) {
          problem = '${file.split('/').last} names no live report that exists';
          break;
        }
        report = _json('$_server/$live');
      }
      figures.addAll(_figures(report));
      final (passed, total) = _counts(report);
      read.add('${file.split('/').last} says $passed of $total');
    }
    for (final s in stated) {
      final figure = '${s.group(1)} of ${s.group(2)}';
      final names = files.map((f) => f.split('/').last).join(', ');
      _claim(
        '$doc:${i + 1} "$figure" from $names',
        problem ??
            (figures.contains(figure)
                ? null
                : '${read.join('; ')}, and no case count gives "$figure"'),
      );
    }
  }
}

void _runSpecSources(List<String> readme) {
  final spec = File('frictional-run.json');
  if (!spec.existsSync()) {
    _claim('frictional-run.json', 'missing');
    return;
  }
  final json = jsonDecode(spec.readAsStringSync()) as Map<String, dynamic>;
  for (final phase in ['setup', 'run', 'test', 'serve']) {
    final commands = json[phase];
    if (commands is! List) continue;
    for (final c in commands.cast<Map<String, dynamic>>()) {
      final source = c['source'] as String? ?? '';
      final cmd = c['cmd'] as String;
      final n = int.tryParse(source.split(':').last);
      final what = 'frictional-run.json $phase "$cmd" cites $source';
      if (!source.startsWith('README.md:') || n == null) {
        _claim(what, 'not a README.md:N source');
      } else if (n < 1 || n > readme.length) {
        _claim(what, 'README.md has ${readme.length} lines');
      } else {
        _claim(
          what,
          readme[n - 1].trim() == cmd
              ? null
              : 'that line is "${readme[n - 1].trim()}"',
        );
      }
    }
  }
}

void _testCounts(List<String> readme, Map<String, int> ran) {
  // "Expected: 173, 26 and 323 tests pass" (server unit, adapters, app).
  final expected = RegExp(r'Expected: ([\d,]+), ([\d,]+) and ([\d,]+) tests');
  final i = readme.indexWhere(expected.hasMatch);
  if (i < 0) {
    _claim('README.md expected test counts', 'no "Expected: ..." line');
    return;
  }
  final m = expected.firstMatch(readme[i])!;
  int at(int g) => int.parse(m.group(g)!.replaceAll(',', ''));
  final stated = {'server': at(1), 'agents': at(2), 'app': at(3)};
  for (final MapEntry(:key, :value) in ran.entries) {
    _claim(
      'README.md:${i + 1} expects ${stated[key]} $key tests',
      stated[key] == value ? null : '$value ran',
    );
  }
}

void _gateLists() {
  final lines = <String, String>{};
  for (final path in _gateFiles) {
    final file = File(path);
    final line = file.existsSync()
        ? file
              .readAsLinesSync()
              .map((l) => l.replaceFirst(RegExp(r'^[#\s>*-]*'), ''))
              .where((l) => l.startsWith('Gates:'))
              .firstOrNull
        : null;
    if (line == null) {
      _claim(
        '$path lists the gates',
        file.existsSync() ? 'no "Gates:" line' : 'missing',
      );
    } else {
      lines[path] = line.trim();
    }
  }
  if (lines.length < 2) return;
  final first = lines.entries.first;
  for (final e in lines.entries.skip(1)) {
    _claim(
      '${e.key} lists the same gates as ${first.key}',
      e.value == first.value ? null : '"${e.value}" vs "${first.value}"',
    );
  }
}

void _recordings() {
  final dir = Directory('$_server/eval/recordings');
  if (!dir.existsSync()) return;
  for (final f in dir.listSync().whereType<File>().where(
    (f) => f.path.endsWith('.json'),
  )) {
    final about = _json(f.path)['about'] as Map<String, dynamic>? ?? {};
    final live = about['liveReport'];
    _claim(
      '${f.path} names its live run',
      live is String && File('$_server/$live').existsSync()
          ? null
          : 'live report ${live ?? '(none)'} not found',
    );
  }
}

void main(List<String> args) {
  final ran = <String, int>{};
  final i = args.indexOf('--tests');
  if (i >= 0 && i + 1 < args.length) {
    for (final pair in args[i + 1].split(',')) {
      final [name, n] = pair.split('=');
      ran[name] = int.parse(n);
    }
  }
  if (!File('README.md').existsSync()) {
    stderr.writeln('Run from the repository root.');
    exit(64);
  }
  final readme = File('README.md').readAsLinesSync();
  if (ran.isNotEmpty) {
    _testCounts(readme, ran);
  } else {
    for (final doc in _docs) {
      if (File(doc).existsSync()) {
        _evalFigures(doc, File(doc).readAsLinesSync());
      }
    }
    _runSpecSources(readme);
    _gateLists();
    _recordings();
  }
  stdout.writeln('$_checked claims checked, ${_failures.length} wrong.');
  if (_failures.isNotEmpty) exitCode = 1;
}
