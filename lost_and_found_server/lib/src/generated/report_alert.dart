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

abstract class ReportAlert
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ReportAlert._({
    this.id,
    required this.reportId,
    required this.itemId,
    required this.at,
  });

  factory ReportAlert({
    int? id,
    required int reportId,
    required int itemId,
    required DateTime at,
  }) = _ReportAlertImpl;

  factory ReportAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReportAlert(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  static final t = ReportAlertTable();

  static const db = ReportAlertRepository._();

  @override
  int? id;

  int reportId;

  int itemId;

  DateTime at;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ReportAlert]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReportAlert copyWith({
    int? id,
    int? reportId,
    int? itemId,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReportAlert',
      if (id != null) 'id': id,
      'reportId': reportId,
      'itemId': itemId,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ReportAlertInclude include() {
    return ReportAlertInclude._();
  }

  static ReportAlertIncludeList includeList({
    _i1.WhereExpressionBuilder<ReportAlertTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ReportAlertTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ReportAlertTable>? orderByList,
    ReportAlertInclude? include,
  }) {
    return ReportAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReportAlert.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ReportAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReportAlertImpl extends ReportAlert {
  _ReportAlertImpl({
    int? id,
    required int reportId,
    required int itemId,
    required DateTime at,
  }) : super._(
         id: id,
         reportId: reportId,
         itemId: itemId,
         at: at,
       );

  /// Returns a shallow copy of this [ReportAlert]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReportAlert copyWith({
    Object? id = _Undefined,
    int? reportId,
    int? itemId,
    DateTime? at,
  }) {
    return ReportAlert(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      itemId: itemId ?? this.itemId,
      at: at ?? this.at,
    );
  }
}

class ReportAlertUpdateTable extends _i1.UpdateTable<ReportAlertTable> {
  ReportAlertUpdateTable(super.table);

  _i1.ColumnValue<int, int> reportId(int value) => _i1.ColumnValue(
    table.reportId,
    value,
  );

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> at(DateTime value) => _i1.ColumnValue(
    table.at,
    value,
  );
}

class ReportAlertTable extends _i1.Table<int?> {
  ReportAlertTable({super.tableRelation}) : super(tableName: 'report_alert') {
    updateTable = ReportAlertUpdateTable(this);
    reportId = _i1.ColumnInt(
      'reportId',
      this,
    );
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    at = _i1.ColumnDateTime(
      'at',
      this,
    );
  }

  late final ReportAlertUpdateTable updateTable;

  late final _i1.ColumnInt reportId;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnDateTime at;

  @override
  List<_i1.Column> get columns => [
    id,
    reportId,
    itemId,
    at,
  ];
}

class ReportAlertInclude extends _i1.IncludeObject {
  ReportAlertInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ReportAlert.t;
}

class ReportAlertIncludeList extends _i1.IncludeList {
  ReportAlertIncludeList._({
    _i1.WhereExpressionBuilder<ReportAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ReportAlert.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ReportAlert.t;
}

class ReportAlertRepository {
  const ReportAlertRepository._();

  /// Returns a list of [ReportAlert]s matching the given query parameters.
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
  Future<List<ReportAlert>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ReportAlertTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ReportAlertTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ReportAlertTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<ReportAlert>(
      where: where?.call(ReportAlert.t),
      orderBy: orderBy?.call(ReportAlert.t),
      orderByList: orderByList?.call(ReportAlert.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [ReportAlert] matching the given query parameters.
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
  Future<ReportAlert?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ReportAlertTable>? where,
    int? offset,
    _i1.OrderByBuilder<ReportAlertTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ReportAlertTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<ReportAlert>(
      where: where?.call(ReportAlert.t),
      orderBy: orderBy?.call(ReportAlert.t),
      orderByList: orderByList?.call(ReportAlert.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [ReportAlert] by its [id] or null if no such row exists.
  Future<ReportAlert?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<ReportAlert>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [ReportAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [ReportAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ReportAlert>> insert(
    _i1.Session session,
    List<ReportAlert> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ReportAlert>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ReportAlert] and returns the inserted row.
  ///
  /// The returned [ReportAlert] will have its `id` field set.
  Future<ReportAlert> insertRow(
    _i1.Session session,
    ReportAlert row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ReportAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ReportAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ReportAlert>> update(
    _i1.Session session,
    List<ReportAlert> rows, {
    _i1.ColumnSelections<ReportAlertTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ReportAlert>(
      rows,
      columns: columns?.call(ReportAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ReportAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ReportAlert> updateRow(
    _i1.Session session,
    ReportAlert row, {
    _i1.ColumnSelections<ReportAlertTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ReportAlert>(
      row,
      columns: columns?.call(ReportAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ReportAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ReportAlert?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ReportAlertUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ReportAlert>(
      id,
      columnValues: columnValues(ReportAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ReportAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ReportAlert>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ReportAlertUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ReportAlertTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ReportAlertTable>? orderBy,
    _i1.OrderByListBuilder<ReportAlertTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ReportAlert>(
      columnValues: columnValues(ReportAlert.t.updateTable),
      where: where(ReportAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ReportAlert.t),
      orderByList: orderByList?.call(ReportAlert.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ReportAlert]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ReportAlert>> delete(
    _i1.Session session,
    List<ReportAlert> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ReportAlert>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ReportAlert].
  Future<ReportAlert> deleteRow(
    _i1.Session session,
    ReportAlert row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ReportAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ReportAlert>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ReportAlertTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ReportAlert>(
      where: where(ReportAlert.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ReportAlertTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ReportAlert>(
      where: where?.call(ReportAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
