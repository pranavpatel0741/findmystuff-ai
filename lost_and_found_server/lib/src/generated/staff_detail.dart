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

abstract class StaffDetail
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  StaffDetail._({
    this.id,
    required this.itemId,
    required this.kind,
    required this.detail,
    required this.addedBy,
    required this.addedByEmail,
    required this.addedAt,
  });

  factory StaffDetail({
    int? id,
    required int itemId,
    required String kind,
    required String detail,
    required _i1.UuidValue addedBy,
    required String addedByEmail,
    required DateTime addedAt,
  }) = _StaffDetailImpl;

  factory StaffDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaffDetail(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      kind: jsonSerialization['kind'] as String,
      detail: jsonSerialization['detail'] as String,
      addedBy: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['addedBy'],
      ),
      addedByEmail: jsonSerialization['addedByEmail'] as String,
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
    );
  }

  static final t = StaffDetailTable();

  static const db = StaffDetailRepository._();

  @override
  int? id;

  int itemId;

  String kind;

  String detail;

  _i1.UuidValue addedBy;

  String addedByEmail;

  DateTime addedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [StaffDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaffDetail copyWith({
    int? id,
    int? itemId,
    String? kind,
    String? detail,
    _i1.UuidValue? addedBy,
    String? addedByEmail,
    DateTime? addedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaffDetail',
      if (id != null) 'id': id,
      'itemId': itemId,
      'kind': kind,
      'detail': detail,
      'addedBy': addedBy.toJson(),
      'addedByEmail': addedByEmail,
      'addedAt': addedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static StaffDetailInclude include() {
    return StaffDetailInclude._();
  }

  static StaffDetailIncludeList includeList({
    _i1.WhereExpressionBuilder<StaffDetailTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffDetailTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffDetailTable>? orderByList,
    StaffDetailInclude? include,
  }) {
    return StaffDetailIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StaffDetail.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(StaffDetail.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaffDetailImpl extends StaffDetail {
  _StaffDetailImpl({
    int? id,
    required int itemId,
    required String kind,
    required String detail,
    required _i1.UuidValue addedBy,
    required String addedByEmail,
    required DateTime addedAt,
  }) : super._(
         id: id,
         itemId: itemId,
         kind: kind,
         detail: detail,
         addedBy: addedBy,
         addedByEmail: addedByEmail,
         addedAt: addedAt,
       );

  /// Returns a shallow copy of this [StaffDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaffDetail copyWith({
    Object? id = _Undefined,
    int? itemId,
    String? kind,
    String? detail,
    _i1.UuidValue? addedBy,
    String? addedByEmail,
    DateTime? addedAt,
  }) {
    return StaffDetail(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      kind: kind ?? this.kind,
      detail: detail ?? this.detail,
      addedBy: addedBy ?? this.addedBy,
      addedByEmail: addedByEmail ?? this.addedByEmail,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

class StaffDetailUpdateTable extends _i1.UpdateTable<StaffDetailTable> {
  StaffDetailUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<String, String> kind(String value) => _i1.ColumnValue(
    table.kind,
    value,
  );

  _i1.ColumnValue<String, String> detail(String value) => _i1.ColumnValue(
    table.detail,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> addedBy(_i1.UuidValue value) =>
      _i1.ColumnValue(
        table.addedBy,
        value,
      );

  _i1.ColumnValue<String, String> addedByEmail(String value) => _i1.ColumnValue(
    table.addedByEmail,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> addedAt(DateTime value) =>
      _i1.ColumnValue(
        table.addedAt,
        value,
      );
}

class StaffDetailTable extends _i1.Table<int?> {
  StaffDetailTable({super.tableRelation}) : super(tableName: 'staff_detail') {
    updateTable = StaffDetailUpdateTable(this);
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    kind = _i1.ColumnString(
      'kind',
      this,
    );
    detail = _i1.ColumnString(
      'detail',
      this,
    );
    addedBy = _i1.ColumnUuid(
      'addedBy',
      this,
    );
    addedByEmail = _i1.ColumnString(
      'addedByEmail',
      this,
    );
    addedAt = _i1.ColumnDateTime(
      'addedAt',
      this,
    );
  }

  late final StaffDetailUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnString kind;

  late final _i1.ColumnString detail;

  late final _i1.ColumnUuid addedBy;

  late final _i1.ColumnString addedByEmail;

  late final _i1.ColumnDateTime addedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    kind,
    detail,
    addedBy,
    addedByEmail,
    addedAt,
  ];
}

class StaffDetailInclude extends _i1.IncludeObject {
  StaffDetailInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => StaffDetail.t;
}

class StaffDetailIncludeList extends _i1.IncludeList {
  StaffDetailIncludeList._({
    _i1.WhereExpressionBuilder<StaffDetailTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StaffDetail.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => StaffDetail.t;
}

class StaffDetailRepository {
  const StaffDetailRepository._();

  /// Returns a list of [StaffDetail]s matching the given query parameters.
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
  Future<List<StaffDetail>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<StaffDetailTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffDetailTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffDetailTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<StaffDetail>(
      where: where?.call(StaffDetail.t),
      orderBy: orderBy?.call(StaffDetail.t),
      orderByList: orderByList?.call(StaffDetail.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [StaffDetail] matching the given query parameters.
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
  Future<StaffDetail?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<StaffDetailTable>? where,
    int? offset,
    _i1.OrderByBuilder<StaffDetailTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<StaffDetailTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<StaffDetail>(
      where: where?.call(StaffDetail.t),
      orderBy: orderBy?.call(StaffDetail.t),
      orderByList: orderByList?.call(StaffDetail.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [StaffDetail] by its [id] or null if no such row exists.
  Future<StaffDetail?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<StaffDetail>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [StaffDetail]s in the list and returns the inserted rows.
  ///
  /// The returned [StaffDetail]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<StaffDetail>> insert(
    _i1.Session session,
    List<StaffDetail> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<StaffDetail>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [StaffDetail] and returns the inserted row.
  ///
  /// The returned [StaffDetail] will have its `id` field set.
  Future<StaffDetail> insertRow(
    _i1.Session session,
    StaffDetail row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<StaffDetail>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [StaffDetail]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<StaffDetail>> update(
    _i1.Session session,
    List<StaffDetail> rows, {
    _i1.ColumnSelections<StaffDetailTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<StaffDetail>(
      rows,
      columns: columns?.call(StaffDetail.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StaffDetail]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StaffDetail> updateRow(
    _i1.Session session,
    StaffDetail row, {
    _i1.ColumnSelections<StaffDetailTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<StaffDetail>(
      row,
      columns: columns?.call(StaffDetail.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StaffDetail] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StaffDetail?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<StaffDetailUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<StaffDetail>(
      id,
      columnValues: columnValues(StaffDetail.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StaffDetail]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<StaffDetail>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<StaffDetailUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<StaffDetailTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<StaffDetailTable>? orderBy,
    _i1.OrderByListBuilder<StaffDetailTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<StaffDetail>(
      columnValues: columnValues(StaffDetail.t.updateTable),
      where: where(StaffDetail.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StaffDetail.t),
      orderByList: orderByList?.call(StaffDetail.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [StaffDetail]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<StaffDetail>> delete(
    _i1.Session session,
    List<StaffDetail> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<StaffDetail>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [StaffDetail].
  Future<StaffDetail> deleteRow(
    _i1.Session session,
    StaffDetail row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StaffDetail>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<StaffDetail>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<StaffDetailTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<StaffDetail>(
      where: where(StaffDetail.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<StaffDetailTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<StaffDetail>(
      where: where?.call(StaffDetail.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
