import '../seal/seal.dart';

/// The only item columns that may leave the system in an export.
///
/// The export is the likeliest leak (spec §10): one extra column and the
/// sealed attributes are in a spreadsheet the whole office can open. So
/// this is an explicit allow-list, pinned by a test, and nothing from
/// item_sealed can ever be on it.
const exportColumns = [
  'id',
  'category',
  'status',
  'dateLostFound',
  'bin',
  'firstPublicVisibility',
  'purgedAt',
];

/// Every found and lost item as CSV, [exportColumns] only. Staff only.
Future<String> exportItemsCsv(ScopedSession admin) async {
  final rows = await admin.select('items', exportColumns);
  final lines = [
    exportColumns.join(','),
    for (final row in rows)
      [for (final c in exportColumns) _cell(row[c])].join(','),
  ];
  return '${lines.join('\n')}\n';
}

String _cell(Object? value) {
  if (value == null) return '';
  var text = value is DateTime ? value.toUtc().toIso8601String() : '$value';
  // A cell starting like a formula would run as one when the file is
  // opened (a staff-typed bin name such as =HYPERLINK(...)): make it text.
  if (RegExp(r'^[=+\-@\t\r]').hasMatch(text)) text = "'$text";
  final needsQuotes = RegExp(r'[",\n]').hasMatch(text);
  return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
}
