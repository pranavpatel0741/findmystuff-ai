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

abstract class DeskStaff
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  DeskStaff._({
    this.id,
    required this.deskId,
    required this.authUserId,
  });

  factory DeskStaff({
    int? id,
    required int deskId,
    required _i1.UuidValue authUserId,
  }) = _DeskStaffImpl;

  factory DeskStaff.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeskStaff(
      id: jsonSerialization['id'] as int?,
      deskId: jsonSerialization['deskId'] as int,
      authUserId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
    );
  }

  static final t = DeskStaffTable();

  static const db = DeskStaffRepository._();

  @override
  int? id;

  int deskId;

  _i1.UuidValue authUserId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [DeskStaff]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DeskStaff copyWith({
    int? id,
    int? deskId,
    _i1.UuidValue? authUserId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeskStaff',
      if (id != null) 'id': id,
      'deskId': deskId,
      'authUserId': authUserId.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static DeskStaffInclude include() {
    return DeskStaffInclude._();
  }

  static DeskStaffIncludeList includeList({
    _i1.WhereExpressionBuilder<DeskStaffTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskStaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskStaffTable>? orderByList,
    DeskStaffInclude? include,
  }) {
    return DeskStaffIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeskStaff.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(DeskStaff.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeskStaffImpl extends DeskStaff {
  _DeskStaffImpl({
    int? id,
    required int deskId,
    required _i1.UuidValue authUserId,
  }) : super._(
         id: id,
         deskId: deskId,
         authUserId: authUserId,
       );

  /// Returns a shallow copy of this [DeskStaff]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DeskStaff copyWith({
    Object? id = _Undefined,
    int? deskId,
    _i1.UuidValue? authUserId,
  }) {
    return DeskStaff(
      id: id is int? ? id : this.id,
      deskId: deskId ?? this.deskId,
      authUserId: authUserId ?? this.authUserId,
    );
  }
}

class DeskStaffUpdateTable extends _i1.UpdateTable<DeskStaffTable> {
  DeskStaffUpdateTable(super.table);

  _i1.ColumnValue<int, int> deskId(int value) => _i1.ColumnValue(
    table.deskId,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> authUserId(
    _i1.UuidValue value,
  ) => _i1.ColumnValue(
    table.authUserId,
    value,
  );
}

class DeskStaffTable extends _i1.Table<int?> {
  DeskStaffTable({super.tableRelation}) : super(tableName: 'desk_staff') {
    updateTable = DeskStaffUpdateTable(this);
    deskId = _i1.ColumnInt(
      'deskId',
      this,
    );
    authUserId = _i1.ColumnUuid(
      'authUserId',
      this,
    );
  }

  late final DeskStaffUpdateTable updateTable;

  late final _i1.ColumnInt deskId;

  late final _i1.ColumnUuid authUserId;

  @override
  List<_i1.Column> get columns => [
    id,
    deskId,
    authUserId,
  ];
}

class DeskStaffInclude extends _i1.IncludeObject {
  DeskStaffInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => DeskStaff.t;
}

class DeskStaffIncludeList extends _i1.IncludeList {
  DeskStaffIncludeList._({
    _i1.WhereExpressionBuilder<DeskStaffTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(DeskStaff.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => DeskStaff.t;
}

class DeskStaffRepository {
  const DeskStaffRepository._();

  /// Returns a list of [DeskStaff]s matching the given query parameters.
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
  Future<List<DeskStaff>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskStaffTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskStaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskStaffTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<DeskStaff>(
      where: where?.call(DeskStaff.t),
      orderBy: orderBy?.call(DeskStaff.t),
      orderByList: orderByList?.call(DeskStaff.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [DeskStaff] matching the given query parameters.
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
  Future<DeskStaff?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskStaffTable>? where,
    int? offset,
    _i1.OrderByBuilder<DeskStaffTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskStaffTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<DeskStaff>(
      where: where?.call(DeskStaff.t),
      orderBy: orderBy?.call(DeskStaff.t),
      orderByList: orderByList?.call(DeskStaff.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [DeskStaff] by its [id] or null if no such row exists.
  Future<DeskStaff?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<DeskStaff>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [DeskStaff]s in the list and returns the inserted rows.
  ///
  /// The returned [DeskStaff]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<DeskStaff>> insert(
    _i1.Session session,
    List<DeskStaff> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<DeskStaff>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [DeskStaff] and returns the inserted row.
  ///
  /// The returned [DeskStaff] will have its `id` field set.
  Future<DeskStaff> insertRow(
    _i1.Session session,
    DeskStaff row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<DeskStaff>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [DeskStaff]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<DeskStaff>> update(
    _i1.Session session,
    List<DeskStaff> rows, {
    _i1.ColumnSelections<DeskStaffTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<DeskStaff>(
      rows,
      columns: columns?.call(DeskStaff.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DeskStaff]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<DeskStaff> updateRow(
    _i1.Session session,
    DeskStaff row, {
    _i1.ColumnSelections<DeskStaffTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<DeskStaff>(
      row,
      columns: columns?.call(DeskStaff.t),
      transaction: transaction,
    );
  }

  /// Updates a single [DeskStaff] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<DeskStaff?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<DeskStaffUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<DeskStaff>(
      id,
      columnValues: columnValues(DeskStaff.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [DeskStaff]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<DeskStaff>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<DeskStaffUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<DeskStaffTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskStaffTable>? orderBy,
    _i1.OrderByListBuilder<DeskStaffTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<DeskStaff>(
      columnValues: columnValues(DeskStaff.t.updateTable),
      where: where(DeskStaff.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(DeskStaff.t),
      orderByList: orderByList?.call(DeskStaff.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [DeskStaff]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<DeskStaff>> delete(
    _i1.Session session,
    List<DeskStaff> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<DeskStaff>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [DeskStaff].
  Future<DeskStaff> deleteRow(
    _i1.Session session,
    DeskStaff row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<DeskStaff>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<DeskStaff>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<DeskStaffTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<DeskStaff>(
      where: where(DeskStaff.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskStaffTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<DeskStaff>(
      where: where?.call(DeskStaff.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
