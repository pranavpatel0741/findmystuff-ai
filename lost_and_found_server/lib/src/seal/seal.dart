import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;

import '../generated/protocol.dart';

/// The only columns another user may read. Every other column of every
/// table, including any table or column added later, is SEALED (I1).
const claimantReadableColumns = <String, Set<String>>{
  'items': {'id', 'type', 'category', 'status', 'dateLostFound'},
  'item_public': {'id', 'itemId', 'blurredImageKey', 'coarseAttrs', 'intakeDate'},
};

/// On whose behalf a [ScopedSession] reads the database.
enum SessionScope { claimant, admin }

/// Thrown when a session reaches for data its scope may not read. Raised
/// before any SQL is built, so nothing sealed is ever fetched.
class SealViolation implements Exception {
  SealViolation(this.table, [this.column]);

  final String table;
  final String? column;

  @override
  String toString() =>
      'SealViolation: a claimant-scoped session cannot read '
      '${column == null ? table : '$table.$column'}';
}

/// A database session that has declared whose behalf it acts on. [scope] is
/// required and has no default, and the underlying [Session] is private to
/// this library, so every read of item data goes through the checks below.
///
/// Only this library touches the item tables; a test enforces that.
final class ScopedSession {
  ScopedSession(this._session, {required this.scope}) {
    if (scope == SessionScope.admin &&
        !(_session.authenticated?.scopes.contains(Scope.admin) ?? false)) {
      throw StateError('Admin scope needs a signed-in admin');
    }
  }

  final Session _session;
  final SessionScope scope;

  bool canRead(String table, String column) =>
      scope == SessionScope.admin ||
      (claimantReadableColumns[table]?.contains(column) ?? false);

  void _check(String table, Iterable<String> columns) {
    for (final column in columns) {
      if (!canRead(table, column)) throw SealViolation(table, column);
    }
  }

  /// The signed-in user. Claimant reads of their own rows need one.
  UuidValue get _me {
    final auth = _session.authenticated;
    if (auth == null) throw StateError('No signed-in user');
    return auth.authUserId;
  }

  /// Reads [columns] of [table] by name, optionally for one row [id].
  Future<List<Map<String, dynamic>>> select(
    String table,
    List<String> columns, {
    int? id,
  }) {
    return _select(
      table,
      columns,
      where: id == null ? null : '"id" = @id',
      parameters: id == null ? null : {'id': id},
    );
  }

  Future<List<Map<String, dynamic>>> _select(
    String table,
    List<String> columns, {
    String? where,
    Map<String, Object?>? parameters,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    if (columns.isEmpty) throw ArgumentError.value(columns, 'columns');
    _check(table, columns);
    for (final name in [table, ...columns]) {
      if (!_identifier.hasMatch(name)) throw ArgumentError.value(name);
    }

    final sql = StringBuffer('SELECT ')
      ..writeAll(columns.map((c) => '"$c"'), ', ')
      ..write(' FROM "$table"');
    if (where != null) sql.write(' WHERE $where');
    if (orderBy != null) sql.write(' ORDER BY $orderBy');
    if (limit != null) sql.write(' LIMIT $limit');
    if (offset != null) sql.write(' OFFSET $offset');

    final result = await _session.db.unsafeQuery(
      sql.toString(),
      parameters: parameters == null ? null : QueryParameters.named(parameters),
    );
    return [for (final row in result) row.toColumnMap()];
  }

  // ---- What any signed-in user may see of anyone's report ----

  /// Summaries of reports, newest first. [ids] limits to those reports.
  Future<List<ItemSummary>> summaries({
    List<int>? ids,
    String? category,
    int? limit,
    int? offset,
  }) async {
    if (ids != null && ids.isEmpty) return [];
    final where = [
      if (ids != null) '"id" = ANY(@ids)',
      if (category != null) '"category" = @category',
    ];
    final rows = await _select(
      'items',
      _summaryColumns,
      where: where.isEmpty ? null : where.join(' AND '),
      parameters: {
        if (ids != null) 'ids': ids,
        if (category != null) 'category': category,
      },
      orderBy: '"dateLostFound" DESC, "id" DESC',
      limit: limit,
      offset: offset,
    );
    return [for (final row in rows) _summary(row)];
  }

  Future<ItemSummary?> summary(int id) async =>
      (await summaries(ids: [id])).firstOrNull;

  // ---- The reporter's own rows, in full ----

  Future<List<Item>> ownItems() => Item.db.find(
        _session,
        where: (t) => t.reporterId.equals(_me),
        orderBy: (t) => t.id,
        orderDescending: true,
      );

  /// The caller's own report [id], or null if it is not theirs.
  Future<Item?> ownItem(int id) => Item.db.findFirstRow(
        _session,
        where: (t) => t.id.equals(id) & t.reporterId.equals(_me),
      );

  /// Saves a report as the caller's, with the Vision Agent's output sealed
  /// alongside it when there is any.
  Future<Item> insertOwnItem(
    Item item, {
    String? attributes,
    List<double>? embedding,
    String? embeddingModel,
  }) {
    return _session.db.transaction((transaction) async {
      final saved = await Item.db.insertRow(
        _session,
        item.copyWith(reporterId: _me),
        transaction: transaction,
      );
      if (attributes != null || embedding != null) {
        await ItemSealed.db.insertRow(
          _session,
          ItemSealed(
            itemId: saved.id!,
            attributes: attributes,
            embedding: embedding,
            embeddingModel: embeddingModel,
          ),
          transaction: transaction,
        );
      }
      return saved.copyWith(imageUrls: item.imageUrls);
    });
  }

  Future<Item> updateOwnItem(Item item) async {
    if (item.reporterId != _me) throw StateError('Not the reporter');
    return Item.db.updateRow(_session, item);
  }

  Future<void> deleteOwnItem(Item item) async {
    if (item.reporterId != _me) throw StateError('Not the reporter');
    await Item.db.deleteRow(_session, item);
  }

  // ---- Admin ----

  Future<Item?> item(int id) async {
    _check('items', Item.t.columns.map((c) => c.columnName));
    return Item.db.findById(_session, id);
  }

  Future<ItemSealed?> itemSealed(int itemId) async {
    _check('item_sealed', ItemSealed.t.columns.map((c) => c.columnName));
    return ItemSealed.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(itemId),
    );
  }

  Future<ItemPublic?> itemPublic(int itemId) async {
    _check('item_public', ItemPublic.t.columns.map((c) => c.columnName));
    return ItemPublic.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(itemId),
    );
  }
}

/// One active report's search vector. Server-internal: not a protocol type,
/// so no endpoint can return it.
class SealedVector {
  SealedVector(this.itemId, this.type, this.embedding);

  final int itemId;
  final ItemType type;
  final List<double> embedding;
}

/// Vectors of active reports embedded with [model], read from the sealed
/// store for ranking. Callers turn the ids back into [ItemSummary]s through
/// a claimant-scoped session; the vectors never leave the server.
///
/// Returns how many active reports were skipped for lacking such a vector.
Future<(List<SealedVector>, int skipped)> activeVectors(
  Session session, {
  required String model,
}) async {
  final active = await Item.db.find(
    session,
    where: (t) => t.status.equals(ItemStatus.active),
  );
  if (active.isEmpty) return (<SealedVector>[], 0);
  final sealed = await ItemSealed.db.find(
    session,
    where: (t) =>
        t.itemId.inSet({for (final i in active) i.id!}) &
        t.embeddingModel.equals(model),
  );
  final types = {for (final i in active) i.id!: i.type};
  final vectors = [
    for (final s in sealed)
      if (s.embedding != null && s.embedding!.isNotEmpty)
        SealedVector(s.itemId, types[s.itemId]!, s.embedding!),
  ];
  return (vectors, active.length - vectors.length);
}

const _summaryColumns = ['id', 'type', 'category', 'status', 'dateLostFound'];

ItemSummary _summary(Map<String, dynamic> row) => ItemSummary(
      id: row['id'] as int,
      type: ItemType.fromJson(row['type']),
      category: row['category'] as String,
      status: ItemStatus.fromJson(row['status']),
      dateLostFound: row['dateLostFound'] as DateTime,
    );

final _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
