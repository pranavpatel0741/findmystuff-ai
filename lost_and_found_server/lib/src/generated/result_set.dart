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

abstract class ResultSet
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ResultSet._({
    this.id,
    required this.reportId,
    required this.shownAt,
    required this.itemIds,
    this.scores,
    this.cutoff,
    this.matchRule,
    this.skippedItemIds,
    this.droppedByKind,
  });

  factory ResultSet({
    int? id,
    required int reportId,
    required DateTime shownAt,
    required List<int> itemIds,
    List<double>? scores,
    double? cutoff,
    String? matchRule,
    List<int>? skippedItemIds,
    List<int>? droppedByKind,
  }) = _ResultSetImpl;

  factory ResultSet.fromJson(Map<String, dynamic> jsonSerialization) {
    return ResultSet(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      shownAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['shownAt']),
      itemIds: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['itemIds'],
      ),
      scores: jsonSerialization['scores'] == null
          ? null
          : _i2.Protocol().deserialize<List<double>>(
              jsonSerialization['scores'],
            ),
      cutoff: (jsonSerialization['cutoff'] as num?)?.toDouble(),
      matchRule: jsonSerialization['matchRule'] as String?,
      skippedItemIds: jsonSerialization['skippedItemIds'] == null
          ? null
          : _i2.Protocol().deserialize<List<int>>(
              jsonSerialization['skippedItemIds'],
            ),
      droppedByKind: jsonSerialization['droppedByKind'] == null
          ? null
          : _i2.Protocol().deserialize<List<int>>(
              jsonSerialization['droppedByKind'],
            ),
    );
  }

  static final t = ResultSetTable();

  static const db = ResultSetRepository._();

  @override
  int? id;

  int reportId;

  DateTime shownAt;

  List<int> itemIds;

  List<double>? scores;

  double? cutoff;

  String? matchRule;

  List<int>? skippedItemIds;

  List<int>? droppedByKind;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ResultSet]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ResultSet copyWith({
    int? id,
    int? reportId,
    DateTime? shownAt,
    List<int>? itemIds,
    List<double>? scores,
    double? cutoff,
    String? matchRule,
    List<int>? skippedItemIds,
    List<int>? droppedByKind,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ResultSet',
      if (id != null) 'id': id,
      'reportId': reportId,
      'shownAt': shownAt.toJson(),
      'itemIds': itemIds.toJson(),
      if (scores != null) 'scores': scores?.toJson(),
      if (cutoff != null) 'cutoff': cutoff,
      if (matchRule != null) 'matchRule': matchRule,
      if (skippedItemIds != null) 'skippedItemIds': skippedItemIds?.toJson(),
      if (droppedByKind != null) 'droppedByKind': droppedByKind?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ResultSetInclude include() {
    return ResultSetInclude._();
  }

  static ResultSetIncludeList includeList({
    _i1.WhereExpressionBuilder<ResultSetTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ResultSetTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ResultSetTable>? orderByList,
    ResultSetInclude? include,
  }) {
    return ResultSetIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ResultSet.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ResultSet.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ResultSetImpl extends ResultSet {
  _ResultSetImpl({
    int? id,
    required int reportId,
    required DateTime shownAt,
    required List<int> itemIds,
    List<double>? scores,
    double? cutoff,
    String? matchRule,
    List<int>? skippedItemIds,
    List<int>? droppedByKind,
  }) : super._(
         id: id,
         reportId: reportId,
         shownAt: shownAt,
         itemIds: itemIds,
         scores: scores,
         cutoff: cutoff,
         matchRule: matchRule,
         skippedItemIds: skippedItemIds,
         droppedByKind: droppedByKind,
       );

  /// Returns a shallow copy of this [ResultSet]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ResultSet copyWith({
    Object? id = _Undefined,
    int? reportId,
    DateTime? shownAt,
    List<int>? itemIds,
    Object? scores = _Undefined,
    Object? cutoff = _Undefined,
    Object? matchRule = _Undefined,
    Object? skippedItemIds = _Undefined,
    Object? droppedByKind = _Undefined,
  }) {
    return ResultSet(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      shownAt: shownAt ?? this.shownAt,
      itemIds: itemIds ?? this.itemIds.map((e0) => e0).toList(),
      scores: scores is List<double>?
          ? scores
          : this.scores?.map((e0) => e0).toList(),
      cutoff: cutoff is double? ? cutoff : this.cutoff,
      matchRule: matchRule is String? ? matchRule : this.matchRule,
      skippedItemIds: skippedItemIds is List<int>?
          ? skippedItemIds
          : this.skippedItemIds?.map((e0) => e0).toList(),
      droppedByKind: droppedByKind is List<int>?
          ? droppedByKind
          : this.droppedByKind?.map((e0) => e0).toList(),
    );
  }
}

class ResultSetUpdateTable extends _i1.UpdateTable<ResultSetTable> {
  ResultSetUpdateTable(super.table);

  _i1.ColumnValue<int, int> reportId(int value) => _i1.ColumnValue(
    table.reportId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> shownAt(DateTime value) =>
      _i1.ColumnValue(
        table.shownAt,
        value,
      );

  _i1.ColumnValue<List<int>, List<int>> itemIds(List<int> value) =>
      _i1.ColumnValue(
        table.itemIds,
        value,
      );

  _i1.ColumnValue<List<double>, List<double>> scores(List<double>? value) =>
      _i1.ColumnValue(
        table.scores,
        value,
      );

  _i1.ColumnValue<double, double> cutoff(double? value) => _i1.ColumnValue(
    table.cutoff,
    value,
  );

  _i1.ColumnValue<String, String> matchRule(String? value) => _i1.ColumnValue(
    table.matchRule,
    value,
  );

  _i1.ColumnValue<List<int>, List<int>> skippedItemIds(List<int>? value) =>
      _i1.ColumnValue(
        table.skippedItemIds,
        value,
      );

  _i1.ColumnValue<List<int>, List<int>> droppedByKind(List<int>? value) =>
      _i1.ColumnValue(
        table.droppedByKind,
        value,
      );
}

class ResultSetTable extends _i1.Table<int?> {
  ResultSetTable({super.tableRelation}) : super(tableName: 'result_set') {
    updateTable = ResultSetUpdateTable(this);
    reportId = _i1.ColumnInt(
      'reportId',
      this,
    );
    shownAt = _i1.ColumnDateTime(
      'shownAt',
      this,
    );
    itemIds = _i1.ColumnSerializable<List<int>>(
      'itemIds',
      this,
    );
    scores = _i1.ColumnSerializable<List<double>>(
      'scores',
      this,
    );
    cutoff = _i1.ColumnDouble(
      'cutoff',
      this,
    );
    matchRule = _i1.ColumnString(
      'matchRule',
      this,
    );
    skippedItemIds = _i1.ColumnSerializable<List<int>>(
      'skippedItemIds',
      this,
    );
    droppedByKind = _i1.ColumnSerializable<List<int>>(
      'droppedByKind',
      this,
    );
  }

  late final ResultSetUpdateTable updateTable;

  late final _i1.ColumnInt reportId;

  late final _i1.ColumnDateTime shownAt;

  late final _i1.ColumnSerializable<List<int>> itemIds;

  late final _i1.ColumnSerializable<List<double>> scores;

  late final _i1.ColumnDouble cutoff;

  late final _i1.ColumnString matchRule;

  late final _i1.ColumnSerializable<List<int>> skippedItemIds;

  late final _i1.ColumnSerializable<List<int>> droppedByKind;

  @override
  List<_i1.Column> get columns => [
    id,
    reportId,
    shownAt,
    itemIds,
    scores,
    cutoff,
    matchRule,
    skippedItemIds,
    droppedByKind,
  ];
}

class ResultSetInclude extends _i1.IncludeObject {
  ResultSetInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ResultSet.t;
}

class ResultSetIncludeList extends _i1.IncludeList {
  ResultSetIncludeList._({
    _i1.WhereExpressionBuilder<ResultSetTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ResultSet.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ResultSet.t;
}

class ResultSetRepository {
  const ResultSetRepository._();

  /// Returns a list of [ResultSet]s matching the given query parameters.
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
  Future<List<ResultSet>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ResultSetTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ResultSetTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ResultSetTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<ResultSet>(
      where: where?.call(ResultSet.t),
      orderBy: orderBy?.call(ResultSet.t),
      orderByList: orderByList?.call(ResultSet.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [ResultSet] matching the given query parameters.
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
  Future<ResultSet?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ResultSetTable>? where,
    int? offset,
    _i1.OrderByBuilder<ResultSetTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ResultSetTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<ResultSet>(
      where: where?.call(ResultSet.t),
      orderBy: orderBy?.call(ResultSet.t),
      orderByList: orderByList?.call(ResultSet.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [ResultSet] by its [id] or null if no such row exists.
  Future<ResultSet?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<ResultSet>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [ResultSet]s in the list and returns the inserted rows.
  ///
  /// The returned [ResultSet]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ResultSet>> insert(
    _i1.Session session,
    List<ResultSet> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ResultSet>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ResultSet] and returns the inserted row.
  ///
  /// The returned [ResultSet] will have its `id` field set.
  Future<ResultSet> insertRow(
    _i1.Session session,
    ResultSet row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ResultSet>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ResultSet]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ResultSet>> update(
    _i1.Session session,
    List<ResultSet> rows, {
    _i1.ColumnSelections<ResultSetTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ResultSet>(
      rows,
      columns: columns?.call(ResultSet.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ResultSet]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ResultSet> updateRow(
    _i1.Session session,
    ResultSet row, {
    _i1.ColumnSelections<ResultSetTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ResultSet>(
      row,
      columns: columns?.call(ResultSet.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ResultSet] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ResultSet?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ResultSetUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ResultSet>(
      id,
      columnValues: columnValues(ResultSet.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ResultSet]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ResultSet>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ResultSetUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ResultSetTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ResultSetTable>? orderBy,
    _i1.OrderByListBuilder<ResultSetTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ResultSet>(
      columnValues: columnValues(ResultSet.t.updateTable),
      where: where(ResultSet.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ResultSet.t),
      orderByList: orderByList?.call(ResultSet.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ResultSet]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ResultSet>> delete(
    _i1.Session session,
    List<ResultSet> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ResultSet>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ResultSet].
  Future<ResultSet> deleteRow(
    _i1.Session session,
    ResultSet row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ResultSet>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ResultSet>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ResultSetTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ResultSet>(
      where: where(ResultSet.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ResultSetTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ResultSet>(
      where: where?.call(ResultSet.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
