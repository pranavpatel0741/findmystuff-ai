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

abstract class InPersonReturn
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  InPersonReturn._({
    this.id,
    required this.itemId,
    required this.deskId,
    required this.handedOverBy,
    required this.ownerName,
    this.ownerContact,
    required this.described,
    required this.at,
  });

  factory InPersonReturn({
    int? id,
    required int itemId,
    required int deskId,
    required _i1.UuidValue handedOverBy,
    required String ownerName,
    String? ownerContact,
    required String described,
    required DateTime at,
  }) = _InPersonReturnImpl;

  factory InPersonReturn.fromJson(Map<String, dynamic> jsonSerialization) {
    return InPersonReturn(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      deskId: jsonSerialization['deskId'] as int,
      handedOverBy: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['handedOverBy'],
      ),
      ownerName: jsonSerialization['ownerName'] as String,
      ownerContact: jsonSerialization['ownerContact'] as String?,
      described: jsonSerialization['described'] as String,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  static final t = InPersonReturnTable();

  static const db = InPersonReturnRepository._();

  @override
  int? id;

  int itemId;

  int deskId;

  _i1.UuidValue handedOverBy;

  String ownerName;

  String? ownerContact;

  String described;

  DateTime at;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [InPersonReturn]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  InPersonReturn copyWith({
    int? id,
    int? itemId,
    int? deskId,
    _i1.UuidValue? handedOverBy,
    String? ownerName,
    String? ownerContact,
    String? described,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InPersonReturn',
      if (id != null) 'id': id,
      'itemId': itemId,
      'deskId': deskId,
      'handedOverBy': handedOverBy.toJson(),
      'ownerName': ownerName,
      if (ownerContact != null) 'ownerContact': ownerContact,
      'described': described,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static InPersonReturnInclude include() {
    return InPersonReturnInclude._();
  }

  static InPersonReturnIncludeList includeList({
    _i1.WhereExpressionBuilder<InPersonReturnTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<InPersonReturnTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<InPersonReturnTable>? orderByList,
    InPersonReturnInclude? include,
  }) {
    return InPersonReturnIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(InPersonReturn.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(InPersonReturn.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InPersonReturnImpl extends InPersonReturn {
  _InPersonReturnImpl({
    int? id,
    required int itemId,
    required int deskId,
    required _i1.UuidValue handedOverBy,
    required String ownerName,
    String? ownerContact,
    required String described,
    required DateTime at,
  }) : super._(
         id: id,
         itemId: itemId,
         deskId: deskId,
         handedOverBy: handedOverBy,
         ownerName: ownerName,
         ownerContact: ownerContact,
         described: described,
         at: at,
       );

  /// Returns a shallow copy of this [InPersonReturn]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  InPersonReturn copyWith({
    Object? id = _Undefined,
    int? itemId,
    int? deskId,
    _i1.UuidValue? handedOverBy,
    String? ownerName,
    Object? ownerContact = _Undefined,
    String? described,
    DateTime? at,
  }) {
    return InPersonReturn(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      deskId: deskId ?? this.deskId,
      handedOverBy: handedOverBy ?? this.handedOverBy,
      ownerName: ownerName ?? this.ownerName,
      ownerContact: ownerContact is String? ? ownerContact : this.ownerContact,
      described: described ?? this.described,
      at: at ?? this.at,
    );
  }
}

class InPersonReturnUpdateTable extends _i1.UpdateTable<InPersonReturnTable> {
  InPersonReturnUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<int, int> deskId(int value) => _i1.ColumnValue(
    table.deskId,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> handedOverBy(
    _i1.UuidValue value,
  ) => _i1.ColumnValue(
    table.handedOverBy,
    value,
  );

  _i1.ColumnValue<String, String> ownerName(String value) => _i1.ColumnValue(
    table.ownerName,
    value,
  );

  _i1.ColumnValue<String, String> ownerContact(String? value) =>
      _i1.ColumnValue(
        table.ownerContact,
        value,
      );

  _i1.ColumnValue<String, String> described(String value) => _i1.ColumnValue(
    table.described,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> at(DateTime value) => _i1.ColumnValue(
    table.at,
    value,
  );
}

class InPersonReturnTable extends _i1.Table<int?> {
  InPersonReturnTable({super.tableRelation})
    : super(tableName: 'in_person_return') {
    updateTable = InPersonReturnUpdateTable(this);
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    deskId = _i1.ColumnInt(
      'deskId',
      this,
    );
    handedOverBy = _i1.ColumnUuid(
      'handedOverBy',
      this,
    );
    ownerName = _i1.ColumnString(
      'ownerName',
      this,
    );
    ownerContact = _i1.ColumnString(
      'ownerContact',
      this,
    );
    described = _i1.ColumnString(
      'described',
      this,
    );
    at = _i1.ColumnDateTime(
      'at',
      this,
    );
  }

  late final InPersonReturnUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnInt deskId;

  late final _i1.ColumnUuid handedOverBy;

  late final _i1.ColumnString ownerName;

  late final _i1.ColumnString ownerContact;

  late final _i1.ColumnString described;

  late final _i1.ColumnDateTime at;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    deskId,
    handedOverBy,
    ownerName,
    ownerContact,
    described,
    at,
  ];
}

class InPersonReturnInclude extends _i1.IncludeObject {
  InPersonReturnInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => InPersonReturn.t;
}

class InPersonReturnIncludeList extends _i1.IncludeList {
  InPersonReturnIncludeList._({
    _i1.WhereExpressionBuilder<InPersonReturnTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(InPersonReturn.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => InPersonReturn.t;
}

class InPersonReturnRepository {
  const InPersonReturnRepository._();

  /// Returns a list of [InPersonReturn]s matching the given query parameters.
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
  Future<List<InPersonReturn>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<InPersonReturnTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<InPersonReturnTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<InPersonReturnTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<InPersonReturn>(
      where: where?.call(InPersonReturn.t),
      orderBy: orderBy?.call(InPersonReturn.t),
      orderByList: orderByList?.call(InPersonReturn.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [InPersonReturn] matching the given query parameters.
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
  Future<InPersonReturn?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<InPersonReturnTable>? where,
    int? offset,
    _i1.OrderByBuilder<InPersonReturnTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<InPersonReturnTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<InPersonReturn>(
      where: where?.call(InPersonReturn.t),
      orderBy: orderBy?.call(InPersonReturn.t),
      orderByList: orderByList?.call(InPersonReturn.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [InPersonReturn] by its [id] or null if no such row exists.
  Future<InPersonReturn?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<InPersonReturn>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [InPersonReturn]s in the list and returns the inserted rows.
  ///
  /// The returned [InPersonReturn]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<InPersonReturn>> insert(
    _i1.Session session,
    List<InPersonReturn> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<InPersonReturn>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [InPersonReturn] and returns the inserted row.
  ///
  /// The returned [InPersonReturn] will have its `id` field set.
  Future<InPersonReturn> insertRow(
    _i1.Session session,
    InPersonReturn row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<InPersonReturn>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [InPersonReturn]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<InPersonReturn>> update(
    _i1.Session session,
    List<InPersonReturn> rows, {
    _i1.ColumnSelections<InPersonReturnTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<InPersonReturn>(
      rows,
      columns: columns?.call(InPersonReturn.t),
      transaction: transaction,
    );
  }

  /// Updates a single [InPersonReturn]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<InPersonReturn> updateRow(
    _i1.Session session,
    InPersonReturn row, {
    _i1.ColumnSelections<InPersonReturnTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<InPersonReturn>(
      row,
      columns: columns?.call(InPersonReturn.t),
      transaction: transaction,
    );
  }

  /// Updates a single [InPersonReturn] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<InPersonReturn?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<InPersonReturnUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<InPersonReturn>(
      id,
      columnValues: columnValues(InPersonReturn.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [InPersonReturn]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<InPersonReturn>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<InPersonReturnUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<InPersonReturnTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<InPersonReturnTable>? orderBy,
    _i1.OrderByListBuilder<InPersonReturnTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<InPersonReturn>(
      columnValues: columnValues(InPersonReturn.t.updateTable),
      where: where(InPersonReturn.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(InPersonReturn.t),
      orderByList: orderByList?.call(InPersonReturn.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [InPersonReturn]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<InPersonReturn>> delete(
    _i1.Session session,
    List<InPersonReturn> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<InPersonReturn>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [InPersonReturn].
  Future<InPersonReturn> deleteRow(
    _i1.Session session,
    InPersonReturn row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<InPersonReturn>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<InPersonReturn>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<InPersonReturnTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<InPersonReturn>(
      where: where(InPersonReturn.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<InPersonReturnTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<InPersonReturn>(
      where: where?.call(InPersonReturn.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
