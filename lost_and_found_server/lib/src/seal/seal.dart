import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../services/detail_checks.dart';
import '../services/match.dart';
import '../services/match_notes.dart' show itemKinds;

part 'claims.dart';
part 'operations.dart';

/// The only columns another user may read. Every other column of every
/// table, including any table or column added later, is SEALED (I1).
const claimantReadableColumns = <String, Set<String>>{
  // deskId: where a seeker goes to collect an item.
  'items': {'id', 'type', 'category', 'status', 'dateLostFound', 'deskId'},
  'desk': {'id', 'name'},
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
    int? limit,
    int? offset,
  }) async {
    if (ids != null && ids.isEmpty) return [];
    // A found item stays invisible to others until it is published.
    final where = [
      '"status" <> \'${ItemStatus.received.name}\'',
      if (ids != null) '"id" = ANY(@ids)',
    ];
    final rows = await _select(
      'items',
      _summaryColumns,
      where: where.join(' AND '),
      parameters: {
        'ids': ?ids,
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
      // Listed without a picture when every photo showed personal details.
      final key = view['blurredImageKey'] as String?;
      if (key == null) continue;
      final url = await _session.storage.getPublicUrl(
        storageId: _publicStorage,
        path: key,
      );
      if (url != null) imageUrls[view['itemId'] as int] = '$url';
    }
    final desks = await _deskNames({
      for (final row in rows) ?row['deskId'] as int?,
    });
    return [
      for (final row in rows)
        _summary(
          row,
          imageUrls[row['id'] as int],
          desks[row['deskId'] as int?],
        ),
    ];
  }

  /// Desk names by id: where a seeker goes to collect an item.
  Future<Map<int, String>> _deskNames(Set<int> ids) async {
    if (ids.isEmpty) return {};
    return {
      for (final row in await _select(
        'desk',
        ['id', 'name'],
        where: '"id" = ANY(@ids)',
        parameters: {'ids': ids.toList()},
      ))
        row['id'] as int: row['name'] as String,
    };
  }

  Future<ItemSummary?> summary(int id) async =>
      (await summaries(ids: [id])).firstOrNull;

  // ---- Staff at a desk ----

  /// The desk the signed-in staff member works at, if any.
  Future<Desk?> myDesk({Transaction? transaction}) async {
    _requireStaff('desk_staff');
    final link = await DeskStaff.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(_me),
      transaction: transaction,
    );
    return link == null
        ? null
        : Desk.db.findById(_session, link.deskId, transaction: transaction);
  }

  /// Logs a found item someone brought to the signed-in staff member's
  /// desk, which then holds it. [sharpImages] go to private storage; what
  /// the finder told the desk ([finderNote]) and their email, if given, are
  /// sealed alongside.
  Future<Item> logFoundItem(
    Item item, {
    required List<Uint8List> sharpImages,
    Uint8List? contentsImage,
    String? finderNote,
    String? finderEmail,
  }) async {
    final desk = await myDesk();
    if (desk == null || !desk.active) {
      throw IntakeRejected(reason: 'Ask an admin to add you to a desk first.');
    }
    final keys = await _storeSharpImages(_session, sharpImages);
    final contentsKey = contentsImage == null
        ? null
        : (await _storeSharpImages(_session, [contentsImage])).single;
    try {
      return await _session.db.transaction((transaction) async {
        final saved = await Item.db.insertRow(
          _session,
          item.copyWith(reporterId: _me, deskId: desk.id),
          transaction: transaction,
        );
        await ItemSealed.db.insertRow(
          _session,
          ItemSealed(
            itemId: saved.id!,
            sharpImageKeys: keys.isEmpty ? null : keys,
            contentsImageKey: contentsKey,
            finderNote: finderNote,
            finderEmail: finderEmail?.toLowerCase(),
          ),
          transaction: transaction,
        );
        await _audit(
          _session,
          'item',
          saved.id!,
          null,
          saved.status.name,
          _me,
          reason: 'logged at ${desk.name}',
          transaction: transaction,
        );
        return saved;
      });
    } catch (_) {
      for (final key in [...keys, ?contentsKey]) {
        await _session.storage.deleteFile(storageId: _sealedStorage, path: key);
      }
      rethrow;
    }
  }

  /// Staff change an item only at the desk holding it, since that is where
  /// it physically is. One logged before desks has no desk: any staff
  /// member may act on it, to move it to one.
  Future<void> requireHoldingDesk(Item item, {Transaction? transaction}) async {
    _requireStaff('items');
    final held = item.deskId;
    if (held == null) return;
    final mine = await myDesk(transaction: transaction);
    if (mine?.id == held) return;
    throw await _elsewhere(held, transaction);
  }

  /// Whether the caller sees [item]'s sealed record, its sharp photos and
  /// the claims on it, with what claimants sent: staff at the desk holding
  /// it, any staff for an item at no desk yet, and staff at no desk, who
  /// look over every desk without changing anything. Other desks see where
  /// it is and nothing more: it is not their work.
  Future<bool> seesItem(Item item) async {
    _requireStaff('items');
    final held = item.deskId;
    if (held == null) return true;
    final mine = await myDesk();
    return mine == null || mine.id == held;
  }

  /// Refuses, with where the item is, unless the caller [seesItem].
  Future<void> requireDeskView(Item item) async {
    if (await seesItem(item)) return;
    throw await _elsewhere(item.deskId!, null);
  }

  Future<ClaimRejected> _elsewhere(int held, Transaction? transaction) async {
    final desk = await Desk.db.findById(
      _session,
      held,
      transaction: transaction,
    );
    return ClaimRejected(
      reason:
          'This item is at ${desk?.name ?? 'another desk'}. '
          'Staff there handle it.',
    );
  }

  void _requireStaff(String table) {
    if (scope != SessionScope.admin) throw SealViolation(table);
  }

  // ---- The seeker's own loss reports ----

  /// Files a loss report as the caller's. The optional [photo] goes to
  /// private storage; the vectors are sealed with it.
  Future<LossReport> insertOwnLossReport({
    required String text,
    required List<LossField> fields,
    DateTime? lostAt,
    Uint8List? photo,
    List<double>? textVector,
    List<double>? imageVector,
    required String embeddingModel,
  }) async {
    final keys = await _storeSharpImages(_session, [?photo]);
    return LossReport.db.insertRow(
      _session,
      LossReport(
        userId: _me,
        text: text,
        fields: fields,
        lostAt: lostAt,
        filedAt: DateTime.now().toUtc(),
        state: LossReportState.open,
        photoKey: keys.firstOrNull,
        textVector: textVector,
        imageVector: imageVector,
        embeddingModel: embeddingModel,
      ),
    );
  }

  /// Replaces the sealed vectors of the caller's own [report], after the
  /// embedding model changed.
  Future<LossReport> updateOwnLossVectors(
    LossReport report, {
    List<double>? textVector,
    List<double>? imageVector,
    required String embeddingModel,
  }) {
    if (report.userId != _me) throw StateError('Not the seeker');
    return LossReport.db.updateRow(
      _session,
      report.copyWith(
        textVector: textVector,
        imageVector: imageVector,
        embeddingModel: embeddingModel,
      ),
    );
  }

  Future<List<LossReport>> ownLossReports() => LossReport.db.find(
    _session,
    where: (t) => t.userId.equals(_me),
    orderBy: (t) => t.filedAt,
    orderDescending: true,
  );

  /// Desks that asked the caller to come in about an item one of their
  /// open loss reports was shown, newest first, while it is still listed.
  Future<List<(DeskInvite, ItemSummary)>> ownInvites() async {
    final open = {
      for (final r in await ownLossReports())
        if (r.state == LossReportState.open) r.id!,
    };
    if (open.isEmpty) return const [];
    final invites = await DeskInvite.db.find(
      _session,
      where: (t) => t.reportId.inSet(open),
      orderBy: (t) => t.invitedAt,
      orderDescending: true,
    );
    final items = {
      for (final s in await summaries(
        ids: [for (final i in invites) i.itemId],
      ))
        s.id: s,
    };
    return [
      for (final i in invites)
        if (items[i.itemId] case final s? when s.status == ItemStatus.active)
          (i, s),
    ];
  }

  /// The caller's own loss report [id], or null if it is not theirs.
  Future<LossReport?> ownLossReport(int id) => LossReport.db.findFirstRow(
    _session,
    where: (t) => t.id.equals(id) & t.userId.equals(_me),
  );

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

/// Listed found items with search vectors from [model], read from the
/// sealed store for matching. Server-internal: the vectors and kinds never
/// leave the server, and callers turn the ids back into [ItemSummary]s
/// through a claimant-scoped session. The kinds come from the desk's
/// category and what vision called the item; only family names leave the
/// sealed record, and only to the kind check.
///
/// Also returns the listed items skipped for lacking such a vector, so they
/// are recorded and re-embedded rather than silently missed.
Future<(List<MatchCandidate>, List<int> skipped)> matchCandidates(
  Session session, {
  required String model,
}) async {
  final listed = await Item.db.find(
    session,
    where: (t) =>
        t.type.equals(ItemType.found) & t.status.equals(ItemStatus.active),
  );
  if (listed.isEmpty) return (<MatchCandidate>[], <int>[]);
  final sealed = await ItemSealed.db.find(
    session,
    where: (t) =>
        t.itemId.inSet({for (final i in listed) i.id!}) &
        t.embeddingModel.equals(model),
  );
  final byId = {for (final i in listed) i.id!: i};
  final candidates = [
    for (final s in sealed)
      if (s.embedding case final text? when text.isNotEmpty)
        MatchCandidate(
          itemId: s.itemId,
          intakeDate: byId[s.itemId]!.dateLostFound,
          text: text,
          image: s.imageEmbedding,
          kinds: itemKinds(
            tap: byId[s.itemId]!.category,
            attributes: s.attributes,
          ),
        ),
  ];
  final searchable = {for (final c in candidates) c.itemId};
  return (
    candidates,
    [
      for (final i in listed)
        if (!searchable.contains(i.id)) i.id!,
    ],
  );
}

/// The photo a seeker attached to [report], for re-embedding, and for the
/// staff at a desk the report was shown an item from. Never to anyone else.
Future<Uint8List?> lossReportPhoto(Session session, LossReport report) async {
  final key = report.photoKey;
  if (key == null) return null;
  final data = await session.storage.retrieveFile(
    storageId: _sealedStorage,
    path: key,
  );
  return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

/// Records what loss report [reportId] was shown, even when it was nothing,
/// the scores and cut-off behind it, and which listed items it could not be
/// compared with (I6).
Future<void> recordResultSet(
  Session session,
  int reportId,
  List<int> itemIds, {
  List<double>? scores,
  double? cutoff,
  String? rule,
  List<int> skipped = const [],
  List<int>? droppedByKind,
}) async {
  await ResultSet.db.insertRow(
    session,
    ResultSet(
      reportId: reportId,
      shownAt: DateTime.now().toUtc(),
      itemIds: itemIds,
      scores: scores,
      cutoff: cutoff,
      matchRule: rule,
      skippedItemIds: skipped.isEmpty ? null : skipped,
      droppedByKind: droppedByKind,
    ),
  );
}

/// Runs [body] holding the database lock [name]: servers doing it at the
/// same moment take turns. Server-internal; the lock touches no table.
Future<void> whileLocked(
  Session session,
  String name,
  Future<void> Function() body,
) => session.db.transaction((transaction) async {
  await session.db.unsafeQuery(
    'SELECT pg_advisory_xact_lock(hashtext(@name))',
    parameters: QueryParameters.named({'name': name}),
    transaction: transaction,
  );
  await body();
});

/// The desk holding item [itemId], for notices to its staff.
/// Server-internal.
Future<int?> deskIdOf(Session session, int itemId) async =>
    (await Item.db.findById(session, itemId))?.deskId;

/// Every item loss report [reportId] has been shown so far. Server-internal.
Future<Set<int>> shownBefore(Session session, int reportId) async => {
  for (final s in await ResultSet.db.find(
    session,
    where: (t) => t.reportId.equals(reportId),
  ))
    ...s.itemIds,
};

/// The sharp photos of item [itemId], for server-internal steps such as
/// vision analysis. Only [Console.staffPhotos] sends them anywhere: to
/// the staff who see the item, never to a seeker or an assistant (I5).
Future<List<ByteData>> sealedPhotos(Session session, int itemId) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  return [
    for (final key in sealed?.sharpImageKeys ?? const <String>[])
      ?await session.storage.retrieveFile(
        storageId: _sealedStorage,
        path: key,
      ),
  ];
}

/// The finder's photo of what is inside item [itemId], if they took one.
/// Never published or sent to a client.
Future<Uint8List?> sealedContentsPhoto(Session session, int itemId) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  final key = sealed?.contentsImageKey;
  if (key == null) return null;
  final data = await session.storage.retrieveFile(
    storageId: _sealedStorage,
    path: key,
  );
  return data?.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

/// What the finder wrote about item [itemId] at hand-in, if anything. For
/// intake-vision, which reads it as quoted data; never sent to a claimant.
Future<String?> sealedFinderNote(Session session, int itemId) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  return sealed?.finderNote;
}

/// Records what vision read from the finder's contents photo, and the
/// prompt version that read it.
Future<void> recordContents(
  Session session,
  int itemId,
  List<String> contents, {
  required String prompt,
}) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  if (sealed == null) return;
  await ItemSealed.db.updateRow(
    session,
    sealed.copyWith(contentsInside: contents, contentsPrompt: prompt),
  );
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
  String? visionSkill,
  List<int>? piiFrames,
  bool? unverifiable,
  List<double>? imageEmbedding,
}) {
  return session.db.transaction((transaction) async {
    final item = await Item.db.findById(
      session,
      itemId,
      transaction: transaction,
    );
    if (item == null) return;
    await Item.db.updateById(
      session,
      itemId,
      columnValues: (t) => [t.title(title), t.description(description)],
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
      visionSkill: visionSkill,
      piiFrames: piiFrames,
      unverifiable: unverifiable,
      imageEmbedding: imageEmbedding,
    );
    if (sealed == null) {
      await ItemSealed.db.insertRow(session, updated, transaction: transaction);
    } else {
      await ItemSealed.db.updateRow(session, updated, transaction: transaction);
    }
  });
}

/// Records the intake check's verdicts on item [itemId]'s details, and
/// whether the item can be checked with questions now ([unverifiable]).
/// Server-internal: [checks] already carry any staff decisions
/// (mergeStaffDecisions).
Future<void> recordDetailChecks(
  Session session,
  int itemId,
  List<DetailCheck> checks, {
  required String model,
  required String prompt,
  required bool unverifiable,
}) async {
  await ItemSealed.db.updateWhere(
    session,
    columnValues: (t) => [
      t.detailChecks(checks),
      t.checkModel(model),
      t.checkPrompt(prompt),
      t.unverifiable(unverifiable),
    ],
    where: (t) => t.itemId.equals(itemId),
  );
}

/// Publishes a received found item: stores its blurred image in public
/// storage, writes item_public, and makes the item listed. Sets
/// [Item.firstPublicVisibility], which evidence tier 1 relies on. Does
/// nothing if the item is already published.
///
/// [blurredImage] is null when every photo shows personal details: the
/// item is still listed, without a picture, so its owner can find it.
Future<void> publishItem(
  Session session,
  int itemId, {
  required Uint8List? blurredImage,
  required Map<String, String> coarseAttrs,
}) async {
  final existing = await ItemPublic.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  if (existing != null) return;

  final key = blurredImage == null
      ? null
      : 'items/$itemId/${const Uuid().v4()}.jpg';
  if (key != null) {
    await session.storage.storeFile(
      storageId: _publicStorage,
      path: key,
      byteData: ByteData.sublistView(blurredImage!),
    );
  }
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
    await Item.db.updateById(
      session,
      itemId,
      columnValues: (t) => [
        if (item.status == ItemStatus.received) t.status(ItemStatus.active),
        t.firstPublicVisibility(now),
      ],
      transaction: transaction,
    );
    if (item.status == ItemStatus.received) {
      await _audit(
        session,
        'item',
        itemId,
        ItemStatus.received.name,
        ItemStatus.active.name,
        null,
        reason: 'published',
        transaction: transaction,
      );
    }
  });
}

/// Sharp originals live in Serverpod's private storage, which has no public
/// URL.
const _sealedStorage = 'private';

/// Blurred images, the only pictures a seeker sees.
const _publicStorage = 'public';

Future<List<String>> _storeSharpImages(
  Session session,
  List<Uint8List> images, {
  String folder = 'items',
}) async {
  final batch = const Uuid().v4();
  final keys = <String>[];
  for (final (i, image) in images.indexed) {
    final key = '$folder/$batch/$i.jpg';
    await session.storage.storeFile(
      storageId: _sealedStorage,
      path: key,
      byteData: ByteData.sublistView(image),
    );
    keys.add(key);
  }
  return keys;
}

const _summaryColumns = [
  'id',
  'type',
  'category',
  'status',
  'dateLostFound',
  'deskId',
];

ItemSummary _summary(
  Map<String, dynamic> row,
  String? imageUrl,
  String? heldAt,
) => ItemSummary(
  id: row['id'] as int,
  type: ItemType.fromJson(row['type']),
  category: row['category'] as String,
  status: ItemStatus.fromJson(row['status']),
  dateLostFound: row['dateLostFound'] as DateTime,
  imageUrl: imageUrl,
  heldAt: heldAt,
);

final _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
