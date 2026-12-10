import 'dart:io';

/// Appends one row to the repository's `RUN_LOG.md`: every eval run is
/// logged, the failed ones too. `RUN_LOG=off` skips it (scripts/verify.sh
/// sets that for the evals it runs, and logs the whole run itself).
///
/// [report] is a path from the repository root.
void appendRunLog({
  required String command,
  required String result,
  String? report,
  IOSink? out,
}) {
  if (Platform.environment['RUN_LOG'] == 'off') return;
  final log = _findRunLog();
  if (log == null) {
    (out ?? stderr).writeln('RUN_LOG.md not found; this run is not logged.');
    return;
  }
  String cell(String s) => s.replaceAll('|', r'\|').replaceAll('\n', ' ');
  final when = DateTime.now().toUtc().toIso8601String().split('.').first;
  log.writeAsStringSync(
    '| ${when}Z | `${cell(command)}` | ${_commit(log.parent)} | '
    '${cell(result)} | ${report == null ? '' : '[${cell(report)}]($report)'} |\n',
    mode: FileMode.append,
  );
}

/// The nearest RUN_LOG.md at or above the working directory.
File? _findRunLog() {
  var dir = Directory.current.absolute;
  while (true) {
    final file = File('${dir.path}/RUN_LOG.md');
    if (file.existsSync()) return file;
    final parent = dir.parent;
    if (parent.path == dir.path) return null;
    dir = parent;
  }
}

/// The checked-out commit, marked when the working tree has changes.
String _commit(Directory repo) {
  try {
    final head = Process.runSync('git', [
      'rev-parse',
      '--short',
      'HEAD',
    ], workingDirectory: repo.path);
    if (head.exitCode != 0) return 'not a git checkout';
    final status = Process.runSync('git', [
      'status',
      '--porcelain',
    ], workingDirectory: repo.path);
    final dirty = (status.stdout as String).trim().isNotEmpty;
    return '${(head.stdout as String).trim()}${dirty ? ' + uncommitted' : ''}';
  } on ProcessException {
    return 'git not installed';
  }
}
