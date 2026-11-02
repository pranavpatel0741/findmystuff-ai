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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i2;

abstract class ItemPublic
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ItemPublic._({
    this.id,
    required this.itemId,
    this.blurredImageKey,
    required this.coarseAttrs,
    required this.intakeDate,
  });

  factory ItemPublic({
    int? id,
    required int itemId,
    String? blurredImageKey,
    required Map<String, String> coarseAttrs,
    required DateTime intakeDate,
  }) = _ItemPublicImpl;

  factory ItemPublic.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemPublic(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      blurredImageKey: jsonSerialization['blurredImageKey'] as String?,
      coarseAttrs: _i2.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['coarseAttrs'],
      ),
      intakeDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['intakeDate'],
      ),
    );
  }

  static final t = ItemPublicTable();

  static const db = ItemPublicRepository._();

  @override
  int? id;

  int itemId;

  String? blurredImageKey;

  Map<String, String> coarseAttrs;

  DateTime intakeDate;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ItemPublic]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemPublic copyWith({
    int? id,
    int? itemId,
    String? blurredImageKey,
    Map<String, String>? coarseAttrs,
    DateTime? intakeDate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemPublic',
      if (id != null) 'id': id,
      'itemId': itemId,
      if (blurredImageKey != null) 'blurredImageKey': blurredImageKey,
      'coarseAttrs': coarseAttrs.toJson(),
      'intakeDate': intakeDate.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ItemPublic',
      if (id != null) 'id': id,
      'itemId': itemId,
      if (blurredImageKey != null) 'blurredImageKey': blurredImageKey,
      'coarseAttrs': coarseAttrs.toJson(),
      'intakeDate': intakeDate.toJson(),
    };
  }

  static ItemPublicInclude include() {
    return ItemPublicInclude._();
  }

  static ItemPublicIncludeList includeList({
    _i1.WhereExpressionBuilder<ItemPublicTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemPublicTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemPublicTable>? orderByList,
    ItemPublicInclude? include,
  }) {
    return ItemPublicIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ItemPublic.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ItemPublic.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemPublicImpl extends ItemPublic {
  _ItemPublicImpl({
    int? id,
    required int itemId,
    String? blurredImageKey,
    required Map<String, String> coarseAttrs,
    required DateTime intakeDate,
  }) : super._(
         id: id,
         itemId: itemId,
         blurredImageKey: blurredImageKey,
         coarseAttrs: coarseAttrs,
         intakeDate: intakeDate,
       );

  /// Returns a shallow copy of this [ItemPublic]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemPublic copyWith({
    Object? id = _Undefined,
    int? itemId,
    Object? blurredImageKey = _Undefined,
    Map<String, String>? coarseAttrs,
    DateTime? intakeDate,
  }) {
    return ItemPublic(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      blurredImageKey: blurredImageKey is String?
          ? blurredImageKey
          : this.blurredImageKey,
      coarseAttrs:
          coarseAttrs ??
          this.coarseAttrs.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      intakeDate: intakeDate ?? this.intakeDate,
    );
  }
}

class ItemPublicUpdateTable extends _i1.UpdateTable<ItemPublicTable> {
  ItemPublicUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<String, String> blurredImageKey(String? value) =>
      _i1.ColumnValue(
        table.blurredImageKey,
        value,
      );

  _i1.ColumnValue<Map<String, String>, Map<String, String>> coarseAttrs(
    Map<String, String> value,
  ) => _i1.ColumnValue(
    table.coarseAttrs,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> intakeDate(DateTime value) =>
      _i1.ColumnValue(
        table.intakeDate,
        value,
      );
}

class ItemPublicTable extends _i1.Table<int?> {
  ItemPublicTable({super.tableRelation}) : super(tableName: 'item_public') {
    updateTable = ItemPublicUpdateTable(this);
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    blurredImageKey = _i1.ColumnString(
      'blurredImageKey',
      this,
    );
    coarseAttrs = _i1.ColumnSerializable<Map<String, String>>(
      'coarseAttrs',
      this,
    );
    intakeDate = _i1.ColumnDateTime(
      'intakeDate',
      this,
    );
  }

  late final ItemPublicUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnString blurredImageKey;

  late final _i1.ColumnSerializable<Map<String, String>> coarseAttrs;

  late final _i1.ColumnDateTime intakeDate;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    blurredImageKey,
    coarseAttrs,
    intakeDate,
  ];
}

class ItemPublicInclude extends _i1.IncludeObject {
  ItemPublicInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ItemPublic.t;
}

class ItemPublicIncludeList extends _i1.IncludeList {
  ItemPublicIncludeList._({
    _i1.WhereExpressionBuilder<ItemPublicTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ItemPublic.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ItemPublic.t;
}

class ItemPublicRepository {
  const ItemPublicRepository._();

  /// Returns a list of [ItemPublic]s matching the given query parameters.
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
  Future<List<ItemPublic>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemPublicTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemPublicTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemPublicTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<ItemPublic>(
      where: where?.call(ItemPublic.t),
      orderBy: orderBy?.call(ItemPublic.t),
      orderByList: orderByList?.call(ItemPublic.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [ItemPublic] matching the given query parameters.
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
  Future<ItemPublic?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemPublicTable>? where,
    int? offset,
    _i1.OrderByBuilder<ItemPublicTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemPublicTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<ItemPublic>(
      where: where?.call(ItemPublic.t),
      orderBy: orderBy?.call(ItemPublic.t),
      orderByList: orderByList?.call(ItemPublic.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [ItemPublic] by its [id] or null if no such row exists.
  Future<ItemPublic?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<ItemPublic>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [ItemPublic]s in the list and returns the inserted rows.
  ///
  /// The returned [ItemPublic]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ItemPublic>> insert(
    _i1.Session session,
    List<ItemPublic> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ItemPublic>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ItemPublic] and returns the inserted row.
  ///
  /// The returned [ItemPublic] will have its `id` field set.
  Future<ItemPublic> insertRow(
    _i1.Session session,
    ItemPublic row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ItemPublic>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ItemPublic]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ItemPublic>> update(
    _i1.Session session,
    List<ItemPublic> rows, {
    _i1.ColumnSelections<ItemPublicTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ItemPublic>(
      rows,
      columns: columns?.call(ItemPublic.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ItemPublic]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ItemPublic> updateRow(
    _i1.Session session,
    ItemPublic row, {
    _i1.ColumnSelections<ItemPublicTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ItemPublic>(
      row,
      columns: columns?.call(ItemPublic.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ItemPublic] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ItemPublic?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ItemPublicUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ItemPublic>(
      id,
      columnValues: columnValues(ItemPublic.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ItemPublic]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ItemPublic>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ItemPublicUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ItemPublicTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemPublicTable>? orderBy,
    _i1.OrderByListBuilder<ItemPublicTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ItemPublic>(
      columnValues: columnValues(ItemPublic.t.updateTable),
      where: where(ItemPublic.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ItemPublic.t),
      orderByList: orderByList?.call(ItemPublic.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ItemPublic]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ItemPublic>> delete(
    _i1.Session session,
    List<ItemPublic> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ItemPublic>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ItemPublic].
  Future<ItemPublic> deleteRow(
    _i1.Session session,
    ItemPublic row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ItemPublic>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ItemPublic>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ItemPublicTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ItemPublic>(
      where: where(ItemPublic.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemPublicTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ItemPublic>(
      where: where?.call(ItemPublic.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
