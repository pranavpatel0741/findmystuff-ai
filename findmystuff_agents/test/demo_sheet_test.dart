// The accounts sheet the demo scripts read (bin/src/demo_common.dart): the
// local sheet and the grader's private copy give the same accounts, and a
// table that only describes accounts gives none.
import 'dart:io';

import 'package:test/test.dart';

import '../bin/src/demo_common.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('sheet'));
  tearDown(() => dir.deleteSync(recursive: true));

  File sheet(String text) =>
      File('${dir.path}/sheet.md')..writeAsStringSync(text);

  test('reads the local sheet: email, password and role', () {
    final f = sheet('''
# Demo accounts

| Email | Password | Role |
|---|---|---|
| desk@example.test | pw-one | staff |
| Student@example.test | pw-two | student |
''');
    expect(readSheet(f), {
      'desk@example.test': 'pw-one',
      'student@example.test': 'pw-two',
    });
    expect(readStaff(f), {
      'desk@example.test': true,
      'student@example.test': false,
    });
  });

  test('reads the grader\'s copy, with code marks and a desk name', () {
    final f = sheet('''
| Account | Password | Role | Start here for |
|---|---|---|---|
| `desk@example.test` | `pw-one` | Desk staff, Marino Center front desk | Items |
| `student@example.test` | `pw-two` | Student | A report |
''');
    expect(readSheet(f), {
      'desk@example.test': 'pw-one',
      'student@example.test': 'pw-two',
    });
    expect(readStaff(f), {
      'desk@example.test': true,
      'student@example.test': false,
    });
  });

  test('a table that only describes accounts gives no account', () {
    final f = sheet('''
| Account | Role | What's on it |
|---|---|---|
| `desk@example.test` | Desk staff, Marino Center front desk | Items #1–#4 |
| `student@example.test` | Student | An open report |
''');
    expect(readSheet(f), isEmpty);
  });
}
