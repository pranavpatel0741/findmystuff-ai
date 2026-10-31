import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;

import '../generated/protocol.dart';

/// The only columns another user may read. Every other column of every
/// table, including any table or column added later, is SEALED (I1).
const claimantReadableColumns = <String, Set<String>>{
  'items': {'id', 'type', 'category', 'status', 'dateLostFound'},
  'item_public': {
    'id',
    'itemId',
    'blurredImageKey',
    'coarseAttrs',
    'intakeDate',
  },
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
    // A found item stays invisible to others until it is published.
    final where = [
      '"status" <> \'${ItemStatus.received.name}\'',
      if (ids != null) '"id" = ANY(@ids)',
      if (category != null) '"category" = @category',
    ];
    final rows = await _select(
      'items',
      _summaryColumns,
      where: where.join(' AND '),
      parameters: {
        if (ids != null) 'ids': ids,
        if (category != null) 'category': category,
      },
      orderBy: '"dateLostFound" DESC, "id" DESC',
      limit: limit,
      offset: offset,
    );
    if (rows.isEmpty) return [];

    final views = await _select(
      'item_public',
      ['itemId', 'blurredImageKey'],
      where: '"itemId" = ANY(@ids)',
      parameters: {
        'ids': [for (final row in rows) row['id'] as int],
      },
    );
    final imageUrls = <int, String>{};
    for (final view in views) {
      final url = await _session.storage.getPublicUrl(
        storageId: _publicStorage,
        path: view['blurredImageKey'] as String,
      );
      if (url != null) imageUrls[view['itemId'] as int] = '$url';
    }
    return [
      for (final row in rows) _summary(row, imageUrls[row['id'] as int]),
    ];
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

  /// Saves a report as the caller's. [sharpImages] go to private storage and
  /// the Vision Agent's output, when there is any, is sealed alongside.
  Future<Item> insertOwnItem(
    Item item, {
    List<Uint8List>? sharpImages,
    String? attributes,
    List<double>? embedding,
    String? embeddingModel,
  }) async {
    final keys = await _storeSharpImages(_session, sharpImages ?? []);
    try {
      return await _session.db.transaction((transaction) async {
        final saved = await Item.db.insertRow(
          _session,
          item.copyWith(reporterId: _me),
          transaction: transaction,
        );
        if (keys.isNotEmpty || attributes != null || embedding != null) {
          await ItemSealed.db.insertRow(
            _session,
            ItemSealed(
              itemId: saved.id!,
              sharpImageKeys: keys.isEmpty ? null : keys,
              attributes: attributes,
              embedding: embedding,
              embeddingModel: embeddingModel,
            ),
            transaction: transaction,
          );
        }
        return saved.copyWith(imageUrls: item.imageUrls);
      });
    } catch (_) {
      for (final key in keys) {
        await _session.storage.deleteFile(storageId: _sealedStorage, path: key);
      }
      rethrow;
    }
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

/// The sharp photos of report [itemId], for server-internal steps such as
/// vision analysis. Never send them to a client (I5).
Future<List<ByteData>> sealedPhotos(Session session, int itemId) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  return [
    for (final key in sealed?.sharpImageKeys ?? const <String>[])
      if (await session.storage.retrieveFile(
            storageId: _sealedStorage,
            path: key,
          )
          case final data?)
        data,
  ];
}

/// Records what the Vision Agent made of report [itemId]: the analysis and
/// vector are sealed, and the report's own title and description updated.
Future<void> recordVisionOutput(
  Session session,
  int itemId, {
  required String title,
  required String description,
  required String attributes,
  required List<double> embedding,
  required String embeddingModel,
  String? visionModel,
  String? visionPrompt,
  List<int>? piiFrames,
  bool? unverifiable,
}) {
  return session.db.transaction((transaction) async {
    final item = await Item.db.findById(
      session,
      itemId,
      transaction: transaction,
    );
    if (item == null) return;
    await Item.db.updateRow(
      session,
      item.copyWith(title: title, description: description),
      transaction: transaction,
    );
    final sealed = await ItemSealed.db.findFirstRow(
      session,
      where: (t) => t.itemId.equals(itemId),
      transaction: transaction,
    );
    final updated = (sealed ?? ItemSealed(itemId: itemId)).copyWith(
      attributes: attributes,
      embedding: embedding,
      embeddingModel: embeddingModel,
      visionModel: visionModel,
      visionPrompt: visionPrompt,
      piiFrames: piiFrames,
      unverifiable: unverifiable,
    );
    if (sealed == null) {
      await ItemSealed.db.insertRow(session, updated, transaction: transaction);
    } else {
      await ItemSealed.db.updateRow(session, updated, transaction: transaction);
    }
  });
}

/// Publishes a received found item: stores its blurred image in public
/// storage, writes item_public, and makes the item listed. Sets
/// [Item.firstPublicVisibility], which evidence tier 1 relies on. Does
/// nothing if the item is already published.
Future<void> publishItem(
  Session session,
  int itemId, {
  required Uint8List blurredImage,
  required Map<String, String> coarseAttrs,
}) async {
  final existing = await ItemPublic.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  if (existing != null) return;

  final key = 'items/$itemId/${const Uuid().v4()}.jpg';
  await session.storage.storeFile(
    storageId: _publicStorage,
    path: key,
    byteData: ByteData.sublistView(blurredImage),
  );
  final now = DateTime.now().toUtc();
  await session.db.transaction((transaction) async {
    final item = await Item.db.findById(
      session,
      itemId,
      transaction: transaction,
    );
    if (item == null) return;
    await ItemPublic.db.insertRow(
      session,
      ItemPublic(
        itemId: itemId,
        blurredImageKey: key,
        coarseAttrs: coarseAttrs,
        intakeDate: item.dateLostFound,
      ),
      transaction: transaction,
    );
    await Item.db.updateRow(
      session,
      item.copyWith(
        status: item.status == ItemStatus.received
            ? ItemStatus.active
            : item.status,
        firstPublicVisibility: now,
      ),
      transaction: transaction,
    );
  });
}

/// Sharp originals live in Serverpod's private storage, which has no public
/// URL.
const _sealedStorage = 'private';

/// Blurred images, the only pictures a seeker sees.
const _publicStorage = 'public';

Future<List<String>> _storeSharpImages(
  Session session,
  List<Uint8List> images,
) async {
  final batch = const Uuid().v4();
  final keys = <String>[];
  for (final (i, image) in images.indexed) {
    final key = 'items/$batch/$i.jpg';
    await session.storage.storeFile(
      storageId: _sealedStorage,
      path: key,
      byteData: ByteData.sublistView(image),
    );
    keys.add(key);
  }
  return keys;
}

const _summaryColumns = ['id', 'type', 'category', 'status', 'dateLostFound'];

ItemSummary _summary(Map<String, dynamic> row, String? imageUrl) => ItemSummary(
  id: row['id'] as int,
  type: ItemType.fromJson(row['type']),
  category: row['category'] as String,
  status: ItemStatus.fromJson(row['status']),
  dateLostFound: row['dateLostFound'] as DateTime,
  imageUrl: imageUrl,
);

final _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
