import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:test/test.dart';

/// Serverpod hands every endpoint a raw `Session`, and generated models such
/// as `ItemSealed.db` work with any session. So only lib/src/seal/ may touch
/// the item tables; everything else goes through a `ScopedSession`. This test
/// holds that line.
void main() {
  const itemTables = {
    'items',
    'item_sealed',
    'item_public',
    'loss_report',
    'result_set',
    'claims',
    'challenge',
    'claim_decision',
    'audit_log',
    'staff_detail',
    'photo_check',
  };
  final itemClasses = {
    for (final t in Protocol.targetTableDefinitions)
      if (itemTables.contains(t.name)) t.dartName!,
  };

  test('only the seal library touches item tables', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.startsWith('lib/src/seal/'))
        .where((f) => !f.path.startsWith('lib/src/generated/'))
        // The Blob Storage backend itself: it stores and returns the bytes
        // the seal hands it, and reads nothing on its own.
        .where(
          (f) => f.path != 'lib/src/services/storage/azure_blob_storage.dart',
        );
    final violations = [
      for (final f in files)
        for (final v in violationsIn(f.readAsStringSync(), itemClasses))
          '${f.path}: $v',
    ];
    expect(violations, isEmpty);
  });

  test('the scan catches what it is meant to catch', () {
    expect(itemClasses, {
      'Item',
      'ItemSealed',
      'ItemPublic',
      'LossReport',
      'ResultSet',
      'Claim',
      'Challenge',
      'ClaimDecision',
      'AuditLog',
      'StaffDetail',
      'PhotoCheck',
    });

    expect(violationsIn('Item.db.find(session)', itemClasses), ['Item.db']);
    expect(violationsIn('ItemSealed x;', itemClasses), ['ItemSealed']);
    expect(violationsIn('session.db.unsafeQuery(sql)', itemClasses), [
      'unsafeQuery',
    ]);
    expect(
      violationsIn('Future<Item> f(); ItemSummary s;', itemClasses),
      isEmpty,
    );
    expect(violationsIn('// Item.db in a comment', itemClasses), isEmpty);
    expect(
      violationsIn(
        "session.storage.retrieveFile(storageId: 'private')",
        itemClasses,
      ),
      ['retrieveFile'],
    );
  });
}

// Raw SQL, and file storage: sharp photos are sealed too.
final _rawSql = [
  'unsafeQuery',
  'unsafeExecute',
  'unsafeSimple',
  'storeFile',
  'retrieveFile',
];

List<String> violationsIn(String source, Set<String> itemClasses) {
  final code = source.replaceAll(RegExp(r'//.*'), '');
  return [
    for (final name in itemClasses)
      if (RegExp('\\b$name\\.db\\b').hasMatch(code)) '$name.db',
    if (RegExp(r'\bItemSealed\b').hasMatch(code)) 'ItemSealed',
    for (final token in _rawSql)
      if (code.contains(token)) token,
  ];
}
