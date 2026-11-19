/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import 'detail_check.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class ItemSealed
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ItemSealed._({
    this.id,
    required this.itemId,
    this.sharpImageKeys,
    this.contentsImageKey,
    this.contentsInside,
    this.contentsPrompt,
    this.finderNote,
    this.finderEmail,
    this.attributes,
    this.visionModel,
    this.visionPrompt,
    this.visionSkill,
    this.detailChecks,
    this.checkModel,
    this.checkPrompt,
    this.piiFrames,
    this.unverifiable,
    this.embedding,
    this.imageEmbedding,
    this.embeddingModel,
  });

  factory ItemSealed({
    int? id,
    required int itemId,
    List<String>? sharpImageKeys,
    String? contentsImageKey,
    List<String>? contentsInside,
    String? contentsPrompt,
    String? finderNote,
    String? finderEmail,
    String? attributes,
    String? visionModel,
    String? visionPrompt,
    String? visionSkill,
    List<_i2.DetailCheck>? detailChecks,
    String? checkModel,
    String? checkPrompt,
    List<int>? piiFrames,
    bool? unverifiable,
    List<double>? embedding,
    List<double>? imageEmbedding,
    String? embeddingModel,
  }) = _ItemSealedImpl;

  factory ItemSealed.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemSealed(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      sharpImageKeys: jsonSerialization['sharpImageKeys'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['sharpImageKeys'],
            ),
      contentsImageKey: jsonSerialization['contentsImageKey'] as String?,
      contentsInside: jsonSerialization['contentsInside'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['contentsInside'],
            ),
      contentsPrompt: jsonSerialization['contentsPrompt'] as String?,
      finderNote: jsonSerialization['finderNote'] as String?,
      finderEmail: jsonSerialization['finderEmail'] as String?,
      attributes: jsonSerialization['attributes'] as String?,
      visionModel: jsonSerialization['visionModel'] as String?,
      visionPrompt: jsonSerialization['visionPrompt'] as String?,
      visionSkill: jsonSerialization['visionSkill'] as String?,
      detailChecks: jsonSerialization['detailChecks'] == null
          ? null
          : _i3.Protocol().deserialize<List<_i2.DetailCheck>>(
              jsonSerialization['detailChecks'],
            ),
      checkModel: jsonSerialization['checkModel'] as String?,
      checkPrompt: jsonSerialization['checkPrompt'] as String?,
      piiFrames: jsonSerialization['piiFrames'] == null
          ? null
          : _i3.Protocol().deserialize<List<int>>(
              jsonSerialization['piiFrames'],
            ),
      unverifiable: jsonSerialization['unverifiable'] as bool?,
      embedding: jsonSerialization['embedding'] == null
          ? null
          : _i3.Protocol().deserialize<List<double>>(
              jsonSerialization['embedding'],
            ),
      imageEmbedding: jsonSerialization['imageEmbedding'] == null
          ? null
          : _i3.Protocol().deserialize<List<double>>(
              jsonSerialization['imageEmbedding'],
            ),
      embeddingModel: jsonSerialization['embeddingModel'] as String?,
    );
  }

  static final t = ItemSealedTable();

  static const db = ItemSealedRepository._();

  @override
  int? id;

  int itemId;

  List<String>? sharpImageKeys;

  String? contentsImageKey;

  List<String>? contentsInside;

  String? contentsPrompt;

  String? finderNote;

  String? finderEmail;

  String? attributes;

  String? visionModel;

  String? visionPrompt;

  String? visionSkill;

  List<_i2.DetailCheck>? detailChecks;

  String? checkModel;

  String? checkPrompt;

  List<int>? piiFrames;

  bool? unverifiable;

  List<double>? embedding;

  List<double>? imageEmbedding;

  String? embeddingModel;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ItemSealed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemSealed copyWith({
    int? id,
    int? itemId,
    List<String>? sharpImageKeys,
    String? contentsImageKey,
    List<String>? contentsInside,
    String? contentsPrompt,
    String? finderNote,
    String? finderEmail,
    String? attributes,
    String? visionModel,
    String? visionPrompt,
    String? visionSkill,
    List<_i2.DetailCheck>? detailChecks,
    String? checkModel,
    String? checkPrompt,
    List<int>? piiFrames,
    bool? unverifiable,
    List<double>? embedding,
    List<double>? imageEmbedding,
    String? embeddingModel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemSealed',
      if (id != null) 'id': id,
      'itemId': itemId,
      if (sharpImageKeys != null) 'sharpImageKeys': sharpImageKeys?.toJson(),
      if (contentsImageKey != null) 'contentsImageKey': contentsImageKey,
      if (contentsInside != null) 'contentsInside': contentsInside?.toJson(),
      if (contentsPrompt != null) 'contentsPrompt': contentsPrompt,
      if (finderNote != null) 'finderNote': finderNote,
      if (finderEmail != null) 'finderEmail': finderEmail,
      if (attributes != null) 'attributes': attributes,
      if (visionModel != null) 'visionModel': visionModel,
      if (visionPrompt != null) 'visionPrompt': visionPrompt,
      if (visionSkill != null) 'visionSkill': visionSkill,
      if (detailChecks != null)
        'detailChecks': detailChecks?.toJson(valueToJson: (v) => v.toJson()),
      if (checkModel != null) 'checkModel': checkModel,
      if (checkPrompt != null) 'checkPrompt': checkPrompt,
      if (piiFrames != null) 'piiFrames': piiFrames?.toJson(),
      if (unverifiable != null) 'unverifiable': unverifiable,
      if (embedding != null) 'embedding': embedding?.toJson(),
      if (imageEmbedding != null) 'imageEmbedding': imageEmbedding?.toJson(),
      if (embeddingModel != null) 'embeddingModel': embeddingModel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ItemSealedInclude include() {
    return ItemSealedInclude._();
  }

  static ItemSealedIncludeList includeList({
    _i1.WhereExpressionBuilder<ItemSealedTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemSealedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemSealedTable>? orderByList,
    ItemSealedInclude? include,
  }) {
    return ItemSealedIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ItemSealed.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ItemSealed.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemSealedImpl extends ItemSealed {
  _ItemSealedImpl({
    int? id,
    required int itemId,
    List<String>? sharpImageKeys,
    String? contentsImageKey,
    List<String>? contentsInside,
    String? contentsPrompt,
    String? finderNote,
    String? finderEmail,
    String? attributes,
    String? visionModel,
    String? visionPrompt,
    String? visionSkill,
    List<_i2.DetailCheck>? detailChecks,
    String? checkModel,
    String? checkPrompt,
    List<int>? piiFrames,
    bool? unverifiable,
    List<double>? embedding,
    List<double>? imageEmbedding,
    String? embeddingModel,
  }) : super._(
         id: id,
         itemId: itemId,
         sharpImageKeys: sharpImageKeys,
         contentsImageKey: contentsImageKey,
         contentsInside: contentsInside,
         contentsPrompt: contentsPrompt,
         finderNote: finderNote,
         finderEmail: finderEmail,
         attributes: attributes,
         visionModel: visionModel,
         visionPrompt: visionPrompt,
         visionSkill: visionSkill,
         detailChecks: detailChecks,
         checkModel: checkModel,
         checkPrompt: checkPrompt,
         piiFrames: piiFrames,
         unverifiable: unverifiable,
         embedding: embedding,
         imageEmbedding: imageEmbedding,
         embeddingModel: embeddingModel,
       );

  /// Returns a shallow copy of this [ItemSealed]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemSealed copyWith({
    Object? id = _Undefined,
    int? itemId,
    Object? sharpImageKeys = _Undefined,
    Object? contentsImageKey = _Undefined,
    Object? contentsInside = _Undefined,
    Object? contentsPrompt = _Undefined,
    Object? finderNote = _Undefined,
    Object? finderEmail = _Undefined,
    Object? attributes = _Undefined,
    Object? visionModel = _Undefined,
    Object? visionPrompt = _Undefined,
    Object? visionSkill = _Undefined,
    Object? detailChecks = _Undefined,
    Object? checkModel = _Undefined,
    Object? checkPrompt = _Undefined,
    Object? piiFrames = _Undefined,
    Object? unverifiable = _Undefined,
    Object? embedding = _Undefined,
    Object? imageEmbedding = _Undefined,
    Object? embeddingModel = _Undefined,
  }) {
    return ItemSealed(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      sharpImageKeys: sharpImageKeys is List<String>?
          ? sharpImageKeys
          : this.sharpImageKeys?.map((e0) => e0).toList(),
      contentsImageKey: contentsImageKey is String?
          ? contentsImageKey
          : this.contentsImageKey,
      contentsInside: contentsInside is List<String>?
          ? contentsInside
          : this.contentsInside?.map((e0) => e0).toList(),
      contentsPrompt: contentsPrompt is String?
          ? contentsPrompt
          : this.contentsPrompt,
      finderNote: finderNote is String? ? finderNote : this.finderNote,
      finderEmail: finderEmail is String? ? finderEmail : this.finderEmail,
      attributes: attributes is String? ? attributes : this.attributes,
      visionModel: visionModel is String? ? visionModel : this.visionModel,
      visionPrompt: visionPrompt is String? ? visionPrompt : this.visionPrompt,
      visionSkill: visionSkill is String? ? visionSkill : this.visionSkill,
      detailChecks: detailChecks is List<_i2.DetailCheck>?
          ? detailChecks
          : this.detailChecks?.map((e0) => e0.copyWith()).toList(),
      checkModel: checkModel is String? ? checkModel : this.checkModel,
      checkPrompt: checkPrompt is String? ? checkPrompt : this.checkPrompt,
      piiFrames: piiFrames is List<int>?
          ? piiFrames
          : this.piiFrames?.map((e0) => e0).toList(),
      unverifiable: unverifiable is bool? ? unverifiable : this.unverifiable,
      embedding: embedding is List<double>?
          ? embedding
          : this.embedding?.map((e0) => e0).toList(),
      imageEmbedding: imageEmbedding is List<double>?
          ? imageEmbedding
          : this.imageEmbedding?.map((e0) => e0).toList(),
      embeddingModel: embeddingModel is String?
          ? embeddingModel
          : this.embeddingModel,
    );
  }
}

class ItemSealedUpdateTable extends _i1.UpdateTable<ItemSealedTable> {
  ItemSealedUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> sharpImageKeys(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.sharpImageKeys,
    value,
  );

  _i1.ColumnValue<String, String> contentsImageKey(String? value) =>
      _i1.ColumnValue(
        table.contentsImageKey,
        value,
      );

  _i1.ColumnValue<List<String>, List<String>> contentsInside(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.contentsInside,
    value,
  );

  _i1.ColumnValue<String, String> contentsPrompt(String? value) =>
      _i1.ColumnValue(
        table.contentsPrompt,
        value,
      );

  _i1.ColumnValue<String, String> finderNote(String? value) => _i1.ColumnValue(
    table.finderNote,
    value,
  );

  _i1.ColumnValue<String, String> finderEmail(String? value) => _i1.ColumnValue(
    table.finderEmail,
    value,
  );

  _i1.ColumnValue<String, String> attributes(String? value) => _i1.ColumnValue(
    table.attributes,
    value,
  );

  _i1.ColumnValue<String, String> visionModel(String? value) => _i1.ColumnValue(
    table.visionModel,
    value,
  );

  _i1.ColumnValue<String, String> visionPrompt(String? value) =>
      _i1.ColumnValue(
        table.visionPrompt,
        value,
      );

  _i1.ColumnValue<String, String> visionSkill(String? value) => _i1.ColumnValue(
    table.visionSkill,
    value,
  );

  _i1.ColumnValue<List<_i2.DetailCheck>, List<_i2.DetailCheck>> detailChecks(
    List<_i2.DetailCheck>? value,
  ) => _i1.ColumnValue(
    table.detailChecks,
    value,
  );

  _i1.ColumnValue<String, String> checkModel(String? value) => _i1.ColumnValue(
    table.checkModel,
    value,
  );

  _i1.ColumnValue<String, String> checkPrompt(String? value) => _i1.ColumnValue(
    table.checkPrompt,
    value,
  );

  _i1.ColumnValue<List<int>, List<int>> piiFrames(List<int>? value) =>
      _i1.ColumnValue(
        table.piiFrames,
        value,
      );

  _i1.ColumnValue<bool, bool> unverifiable(bool? value) => _i1.ColumnValue(
    table.unverifiable,
    value,
  );

  _i1.ColumnValue<List<double>, List<double>> embedding(List<double>? value) =>
      _i1.ColumnValue(
        table.embedding,
        value,
      );

  _i1.ColumnValue<List<double>, List<double>> imageEmbedding(
    List<double>? value,
  ) => _i1.ColumnValue(
    table.imageEmbedding,
    value,
  );

  _i1.ColumnValue<String, String> embeddingModel(String? value) =>
      _i1.ColumnValue(
        table.embeddingModel,
        value,
      );
}

class ItemSealedTable extends _i1.Table<int?> {
  ItemSealedTable({super.tableRelation}) : super(tableName: 'item_sealed') {
    updateTable = ItemSealedUpdateTable(this);
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    sharpImageKeys = _i1.ColumnSerializable<List<String>>(
      'sharpImageKeys',
      this,
    );
    contentsImageKey = _i1.ColumnString(
      'contentsImageKey',
      this,
    );
    contentsInside = _i1.ColumnSerializable<List<String>>(
      'contentsInside',
      this,
    );
    contentsPrompt = _i1.ColumnString(
      'contentsPrompt',
      this,
    );
    finderNote = _i1.ColumnString(
      'finderNote',
      this,
    );
    finderEmail = _i1.ColumnString(
      'finderEmail',
      this,
    );
    attributes = _i1.ColumnString(
      'attributes',
      this,
    );
    visionModel = _i1.ColumnString(
      'visionModel',
      this,
    );
    visionPrompt = _i1.ColumnString(
      'visionPrompt',
      this,
    );
    visionSkill = _i1.ColumnString(
      'visionSkill',
      this,
    );
    detailChecks = _i1.ColumnSerializable<List<_i2.DetailCheck>>(
      'detailChecks',
      this,
    );
    checkModel = _i1.ColumnString(
      'checkModel',
      this,
    );
    checkPrompt = _i1.ColumnString(
      'checkPrompt',
      this,
    );
    piiFrames = _i1.ColumnSerializable<List<int>>(
      'piiFrames',
      this,
    );
    unverifiable = _i1.ColumnBool(
      'unverifiable',
      this,
    );
    embedding = _i1.ColumnSerializable<List<double>>(
      'embedding',
      this,
    );
    imageEmbedding = _i1.ColumnSerializable<List<double>>(
      'imageEmbedding',
      this,
    );
    embeddingModel = _i1.ColumnString(
      'embeddingModel',
      this,
    );
  }

  late final ItemSealedUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnSerializable<List<String>> sharpImageKeys;

  late final _i1.ColumnString contentsImageKey;

  late final _i1.ColumnSerializable<List<String>> contentsInside;

  late final _i1.ColumnString contentsPrompt;

  late final _i1.ColumnString finderNote;

  late final _i1.ColumnString finderEmail;

  late final _i1.ColumnString attributes;

  late final _i1.ColumnString visionModel;

  late final _i1.ColumnString visionPrompt;

  late final _i1.ColumnString visionSkill;

  late final _i1.ColumnSerializable<List<_i2.DetailCheck>> detailChecks;

  late final _i1.ColumnString checkModel;

  late final _i1.ColumnString checkPrompt;

  late final _i1.ColumnSerializable<List<int>> piiFrames;

  late final _i1.ColumnBool unverifiable;

  late final _i1.ColumnSerializable<List<double>> embedding;

  late final _i1.ColumnSerializable<List<double>> imageEmbedding;

  late final _i1.ColumnString embeddingModel;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    sharpImageKeys,
    contentsImageKey,
    contentsInside,
    contentsPrompt,
    finderNote,
    finderEmail,
    attributes,
    visionModel,
    visionPrompt,
    visionSkill,
    detailChecks,
    checkModel,
    checkPrompt,
    piiFrames,
    unverifiable,
    embedding,
    imageEmbedding,
    embeddingModel,
  ];
}

class ItemSealedInclude extends _i1.IncludeObject {
  ItemSealedInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ItemSealed.t;
}

class ItemSealedIncludeList extends _i1.IncludeList {
  ItemSealedIncludeList._({
    _i1.WhereExpressionBuilder<ItemSealedTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ItemSealed.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ItemSealed.t;
}

class ItemSealedRepository {
  const ItemSealedRepository._();

  /// Returns a list of [ItemSealed]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<ItemSealed>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemSealedTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemSealedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemSealedTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<ItemSealed>(
      where: where?.call(ItemSealed.t),
      orderBy: orderBy?.call(ItemSealed.t),
      orderByList: orderByList?.call(ItemSealed.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [ItemSealed] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<ItemSealed?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemSealedTable>? where,
    int? offset,
    _i1.OrderByBuilder<ItemSealedTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemSealedTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<ItemSealed>(
      where: where?.call(ItemSealed.t),
      orderBy: orderBy?.call(ItemSealed.t),
      orderByList: orderByList?.call(ItemSealed.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [ItemSealed] by its [id] or null if no such row exists.
  Future<ItemSealed?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<ItemSealed>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [ItemSealed]s in the list and returns the inserted rows.
  ///
  /// The returned [ItemSealed]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ItemSealed>> insert(
    _i1.Session session,
    List<ItemSealed> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ItemSealed>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ItemSealed] and returns the inserted row.
  ///
  /// The returned [ItemSealed] will have its `id` field set.
  Future<ItemSealed> insertRow(
    _i1.Session session,
    ItemSealed row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ItemSealed>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ItemSealed]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ItemSealed>> update(
    _i1.Session session,
    List<ItemSealed> rows, {
    _i1.ColumnSelections<ItemSealedTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ItemSealed>(
      rows,
      columns: columns?.call(ItemSealed.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ItemSealed]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ItemSealed> updateRow(
    _i1.Session session,
    ItemSealed row, {
    _i1.ColumnSelections<ItemSealedTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ItemSealed>(
      row,
      columns: columns?.call(ItemSealed.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ItemSealed] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ItemSealed?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ItemSealedUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ItemSealed>(
      id,
      columnValues: columnValues(ItemSealed.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ItemSealed]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ItemSealed>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ItemSealedUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ItemSealedTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemSealedTable>? orderBy,
    _i1.OrderByListBuilder<ItemSealedTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ItemSealed>(
      columnValues: columnValues(ItemSealed.t.updateTable),
      where: where(ItemSealed.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ItemSealed.t),
      orderByList: orderByList?.call(ItemSealed.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ItemSealed]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ItemSealed>> delete(
    _i1.Session session,
    List<ItemSealed> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ItemSealed>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ItemSealed].
  Future<ItemSealed> deleteRow(
    _i1.Session session,
    ItemSealed row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ItemSealed>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ItemSealed>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ItemSealedTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ItemSealed>(
      where: where(ItemSealed.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemSealedTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ItemSealed>(
      where: where?.call(ItemSealed.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
