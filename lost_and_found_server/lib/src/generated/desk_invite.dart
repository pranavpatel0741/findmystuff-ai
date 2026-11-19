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

abstract class DeskInvite
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  DeskInvite._({
    this.id,
    required this.reportId,
    required this.itemId,
    required this.deskId,
    required this.invitedBy,
    required this.invitedAt,
  });

  factory DeskInvite({
    int? id,
    required int reportId,
    required int itemId,
    required int deskId,
    required _i1.UuidValue invitedBy,
    required DateTime invitedAt,
  }) = _DeskInviteImpl;

  factory DeskInvite.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeskInvite(
      id: jsonSerialization['id'] as int?,
      reportId: jsonSerialization['reportId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      deskId: jsonSerialization['deskId'] as int,
      invitedBy: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['invitedBy'],
      ),
      invitedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['invitedAt'],
      ),
    );
  }

  static final t = DeskInviteTable();

  static const db = DeskInviteRepository._();

  @override
  int? id;

  int reportId;

  int itemId;

  int deskId;

  _i1.UuidValue invitedBy;

  DateTime invitedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [DeskInvite]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DeskInvite copyWith({
    int? id,
    int? reportId,
    int? itemId,
    int? deskId,
    _i1.UuidValue? invitedBy,
    DateTime? invitedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeskInvite',
      if (id != null) 'id': id,
      'reportId': reportId,
      'itemId': itemId,
      'deskId': deskId,
      'invitedBy': invitedBy.toJson(),
      'invitedAt': invitedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static DeskInviteInclude include() {
    return DeskInviteInclude._();
  }

  static DeskInviteIncludeList includeList({
    _i1.WhereExpressionBuilder<DeskInviteTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskInviteTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskInviteTable>? orderByList,
    DeskInviteInclude? include,
  }) {
    return DeskInviteIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeskInvite.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(DeskInvite.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeskInviteImpl extends DeskInvite {
  _DeskInviteImpl({
    int? id,
    required int reportId,
    required int itemId,
    required int deskId,
    required _i1.UuidValue invitedBy,
    required DateTime invitedAt,
  }) : super._(
         id: id,
         reportId: reportId,
         itemId: itemId,
         deskId: deskId,
         invitedBy: invitedBy,
         invitedAt: invitedAt,
       );

  /// Returns a shallow copy of this [DeskInvite]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DeskInvite copyWith({
    Object? id = _Undefined,
    int? reportId,
    int? itemId,
    int? deskId,
    _i1.UuidValue? invitedBy,
    DateTime? invitedAt,
  }) {
    return DeskInvite(
      id: id is int? ? id : this.id,
      reportId: reportId ?? this.reportId,
      itemId: itemId ?? this.itemId,
      deskId: deskId ?? this.deskId,
      invitedBy: invitedBy ?? this.invitedBy,
      invitedAt: invitedAt ?? this.invitedAt,
    );
  }
}

class DeskInviteUpdateTable extends _i1.UpdateTable<DeskInviteTable> {
  DeskInviteUpdateTable(super.table);

  _i1.ColumnValue<int, int> reportId(int value) => _i1.ColumnValue(
    table.reportId,
    value,
  );

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<int, int> deskId(int value) => _i1.ColumnValue(
    table.deskId,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> invitedBy(
    _i1.UuidValue value,
  ) => _i1.ColumnValue(
    table.invitedBy,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> invitedAt(DateTime value) =>
      _i1.ColumnValue(
        table.invitedAt,
        value,
      );
}

class DeskInviteTable extends _i1.Table<int?> {
  DeskInviteTable({super.tableRelation}) : super(tableName: 'desk_invite') {
    updateTable = DeskInviteUpdateTable(this);
    reportId = _i1.ColumnInt(
      'reportId',
      this,
    );
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    deskId = _i1.ColumnInt(
      'deskId',
      this,
    );
    invitedBy = _i1.ColumnUuid(
      'invitedBy',
      this,
    );
    invitedAt = _i1.ColumnDateTime(
      'invitedAt',
      this,
    );
  }

  late final DeskInviteUpdateTable updateTable;

  late final _i1.ColumnInt reportId;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnInt deskId;

  late final _i1.ColumnUuid invitedBy;

  late final _i1.ColumnDateTime invitedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    reportId,
    itemId,
    deskId,
    invitedBy,
    invitedAt,
  ];
}

class DeskInviteInclude extends _i1.IncludeObject {
  DeskInviteInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => DeskInvite.t;
}

class DeskInviteIncludeList extends _i1.IncludeList {
  DeskInviteIncludeList._({
    _i1.WhereExpressionBuilder<DeskInviteTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DeskInvite.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => DeskInvite.t;
}

class DeskInviteRepository {
  const DeskInviteRepository._();

  /// Returns a list of [DeskInvite]s matching the given query parameters.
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
  Future<List<DeskInvite>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskInviteTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskInviteTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskInviteTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<DeskInvite>(
      where: where?.call(DeskInvite.t),
      orderBy: orderBy?.call(DeskInvite.t),
      orderByList: orderByList?.call(DeskInvite.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [DeskInvite] matching the given query parameters.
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
  Future<DeskInvite?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskInviteTable>? where,
    int? offset,
    _i1.OrderByBuilder<DeskInviteTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskInviteTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<DeskInvite>(
      where: where?.call(DeskInvite.t),
      orderBy: orderBy?.call(DeskInvite.t),
      orderByList: orderByList?.call(DeskInvite.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [DeskInvite] by its [id] or null if no such row exists.
  Future<DeskInvite?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<DeskInvite>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [DeskInvite]s in the list and returns the inserted rows.
  ///
  /// The returned [DeskInvite]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<DeskInvite>> insert(
    _i1.Session session,
    List<DeskInvite> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<DeskInvite>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [DeskInvite] and returns the inserted row.
  ///
  /// The returned [DeskInvite] will have its `id` field set.
  Future<DeskInvite> insertRow(
    _i1.Session session,
    DeskInvite row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<DeskInvite>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [DeskInvite]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<DeskInvite>> update(
    _i1.Session session,
    List<DeskInvite> rows, {
    _i1.ColumnSelections<DeskInviteTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<DeskInvite>(
      rows,
      columns: columns?.call(DeskInvite.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DeskInvite]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DeskInvite> updateRow(
    _i1.Session session,
    DeskInvite row, {
    _i1.ColumnSelections<DeskInviteTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<DeskInvite>(
      row,
      columns: columns?.call(DeskInvite.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DeskInvite] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DeskInvite?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<DeskInviteUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<DeskInvite>(
      id,
      columnValues: columnValues(DeskInvite.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DeskInvite]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<DeskInvite>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<DeskInviteUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<DeskInviteTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskInviteTable>? orderBy,
    _i1.OrderByListBuilder<DeskInviteTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<DeskInvite>(
      columnValues: columnValues(DeskInvite.t.updateTable),
      where: where(DeskInvite.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeskInvite.t),
      orderByList: orderByList?.call(DeskInvite.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [DeskInvite]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<DeskInvite>> delete(
    _i1.Session session,
    List<DeskInvite> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<DeskInvite>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [DeskInvite].
  Future<DeskInvite> deleteRow(
    _i1.Session session,
    DeskInvite row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DeskInvite>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<DeskInvite>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<DeskInviteTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<DeskInvite>(
      where: where(DeskInvite.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskInviteTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<DeskInvite>(
      where: where?.call(DeskInvite.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
