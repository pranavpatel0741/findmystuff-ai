import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/export.dart';
import 'package:test/test.dart';

/// The export is the likeliest leak of sealed details. Its columns are
/// pinned here: adding one fails this test until someone edits it on purpose.
void main() {
  test('the export allow-list is exactly what policy allows', () {
    expect(exportColumns, [
      'id',
      'category',
      'status',
      'dateLostFound',
      'bin',
      'firstPublicVisibility',
      'purgedAt',
    ]);
  });

  test('every exported column is on items; nothing sealed is', () {
    Set<String> columnsOf(String table) => {
      for (final c
          in Protocol.targetTableDefinitions
              .singleWhere((t) => t.name == table)
              .columns)
        c.name,
    };
    expect(columnsOf('items'), containsAll(exportColumns));
    final sealed = columnsOf('item_sealed')..remove('id');
    expect(exportColumns.toSet().intersection(sealed), isEmpty);
  });
}
