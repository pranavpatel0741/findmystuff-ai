import 'dart:io';

import 'package:test/test.dart';

/// M1 acceptance: constructing a session without a scope is a type error.
///
/// Writes two files into the package, one with a scope and one without, and
/// runs the analyzer on them. The scoped file is the control: it shows the
/// error comes from the missing scope and not from anything else.
void main() {
  late Directory dir;

  setUp(() {
    dir = Directory('test/unit/_scope_fixture')..createSync();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test(
    'ScopedSession without a scope does not compile',
    () async {
      final unscoped = _write(dir, 'unscoped.dart', 'ScopedSession(s)');
      final scoped = _write(
        dir,
        'scoped.dart',
        'ScopedSession(s, scope: SessionScope.claimant)',
      );

      final result = await Process.run(
        'dart',
        ['analyze', '--format=machine', unscoped.path, scoped.path],
      );
      final errors = '${result.stdout}${result.stderr}'
          .split('\n')
          .where((line) => line.startsWith('ERROR|'))
          .toList();

      expect(
        errors.where((e) => e.contains('unscoped.dart')),
        [contains('MISSING_REQUIRED_ARGUMENT')],
      );
      expect(errors.where((e) => e.contains('/scoped.dart')), isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

File _write(Directory dir, String name, String construction) =>
    File('${dir.path}/$name')..writeAsStringSync('''
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:serverpod/serverpod.dart';

ScopedSession build(Session s) => $construction;
''');
