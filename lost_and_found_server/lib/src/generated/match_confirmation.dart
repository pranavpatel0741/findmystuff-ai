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

abstract class MatchConfirmation
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  MatchConfirmation._({
    this.id,
    required this.lostItemId,
    required this.foundItemId,
    required this.loserUserId,
    required this.finderUserId,
    this.matchRequestId,
    required this.confirmedAt,
    this.notes,
  });

  factory MatchConfirmation({
    int? id,
    required int lostItemId,
    required int foundItemId,
    required int loserUserId,
    required int finderUserId,
    int? matchRequestId,
    required DateTime confirmedAt,
    String? notes,
  }) = _MatchConfirmationImpl;

  factory MatchConfirmation.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchConfirmation(
      id: jsonSerialization['id'] as int?,
      lostItemId: jsonSerialization['lostItemId'] as int,
      foundItemId: jsonSerialization['foundItemId'] as int,
      loserUserId: jsonSerialization['loserUserId'] as int,
      finderUserId: jsonSerialization['finderUserId'] as int,
      matchRequestId: jsonSerialization['matchRequestId'] as int?,
      confirmedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['confirmedAt'],
      ),
      notes: jsonSerialization['notes'] as String?,
    );
  }

  static final t = MatchConfirmationTable();

  static const db = MatchConfirmationRepository._();

  @override
  int? id;

  int lostItemId;

  int foundItemId;

  int loserUserId;

  int finderUserId;

  int? matchRequestId;

  DateTime confirmedAt;

  String? notes;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [MatchConfirmation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  MatchConfirmation copyWith({
    int? id,
    int? lostItemId,
    int? foundItemId,
    int? loserUserId,
    int? finderUserId,
    int? matchRequestId,
    DateTime? confirmedAt,
    String? notes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchConfirmation',
      if (id != null) 'id': id,
      'lostItemId': lostItemId,
      'foundItemId': foundItemId,
      'loserUserId': loserUserId,
      'finderUserId': finderUserId,
      if (matchRequestId != null) 'matchRequestId': matchRequestId,
      'confirmedAt': confirmedAt.toJson(),
      if (notes != null) 'notes': notes,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchConfirmation',
      if (id != null) 'id': id,
      'lostItemId': lostItemId,
      'foundItemId': foundItemId,
      'loserUserId': loserUserId,
      'finderUserId': finderUserId,
      if (matchRequestId != null) 'matchRequestId': matchRequestId,
      'confirmedAt': confirmedAt.toJson(),
      if (notes != null) 'notes': notes,
    };
  }

  static MatchConfirmationInclude include() {
    return MatchConfirmationInclude._();
  }

  static MatchConfirmationIncludeList includeList({
    _i1.WhereExpressionBuilder<MatchConfirmationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<MatchConfirmationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<MatchConfirmationTable>? orderByList,
    MatchConfirmationInclude? include,
  }) {
    return MatchConfirmationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchConfirmation.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(MatchConfirmation.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchConfirmationImpl extends MatchConfirmation {
  _MatchConfirmationImpl({
    int? id,
    required int lostItemId,
    required int foundItemId,
    required int loserUserId,
    required int finderUserId,
    int? matchRequestId,
    required DateTime confirmedAt,
    String? notes,
  }) : super._(
         id: id,
         lostItemId: lostItemId,
         foundItemId: foundItemId,
         loserUserId: loserUserId,
         finderUserId: finderUserId,
         matchRequestId: matchRequestId,
         confirmedAt: confirmedAt,
         notes: notes,
       );

  /// Returns a shallow copy of this [MatchConfirmation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  MatchConfirmation copyWith({
    Object? id = _Undefined,
    int? lostItemId,
    int? foundItemId,
    int? loserUserId,
    int? finderUserId,
    Object? matchRequestId = _Undefined,
    DateTime? confirmedAt,
    Object? notes = _Undefined,
  }) {
    return MatchConfirmation(
      id: id is int? ? id : this.id,
      lostItemId: lostItemId ?? this.lostItemId,
      foundItemId: foundItemId ?? this.foundItemId,
      loserUserId: loserUserId ?? this.loserUserId,
      finderUserId: finderUserId ?? this.finderUserId,
      matchRequestId: matchRequestId is int?
          ? matchRequestId
          : this.matchRequestId,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      notes: notes is String? ? notes : this.notes,
    );
  }
}

class MatchConfirmationUpdateTable
    extends _i1.UpdateTable<MatchConfirmationTable> {
  MatchConfirmationUpdateTable(super.table);

  _i1.ColumnValue<int, int> lostItemId(int value) => _i1.ColumnValue(
    table.lostItemId,
    value,
  );

  _i1.ColumnValue<int, int> foundItemId(int value) => _i1.ColumnValue(
    table.foundItemId,
    value,
  );

  _i1.ColumnValue<int, int> loserUserId(int value) => _i1.ColumnValue(
    table.loserUserId,
    value,
  );

  _i1.ColumnValue<int, int> finderUserId(int value) => _i1.ColumnValue(
    table.finderUserId,
    value,
  );

  _i1.ColumnValue<int, int> matchRequestId(int? value) => _i1.ColumnValue(
    table.matchRequestId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> confirmedAt(DateTime value) =>
      _i1.ColumnValue(
        table.confirmedAt,
        value,
      );

  _i1.ColumnValue<String, String> notes(String? value) => _i1.ColumnValue(
    table.notes,
    value,
  );
}

class MatchConfirmationTable extends _i1.Table<int?> {
  MatchConfirmationTable({super.tableRelation})
    : super(tableName: 'match_confirmations') {
    updateTable = MatchConfirmationUpdateTable(this);
    lostItemId = _i1.ColumnInt(
      'lostItemId',
      this,
    );
    foundItemId = _i1.ColumnInt(
      'foundItemId',
      this,
    );
    loserUserId = _i1.ColumnInt(
      'loserUserId',
      this,
    );
    finderUserId = _i1.ColumnInt(
      'finderUserId',
      this,
    );
    matchRequestId = _i1.ColumnInt(
      'matchRequestId',
      this,
    );
    confirmedAt = _i1.ColumnDateTime(
      'confirmedAt',
      this,
    );
    notes = _i1.ColumnString(
      'notes',
      this,
    );
  }

  late final MatchConfirmationUpdateTable updateTable;

  late final _i1.ColumnInt lostItemId;

  late final _i1.ColumnInt foundItemId;

  late final _i1.ColumnInt loserUserId;

  late final _i1.ColumnInt finderUserId;

  late final _i1.ColumnInt matchRequestId;

  late final _i1.ColumnDateTime confirmedAt;

  late final _i1.ColumnString notes;

  @override
  List<_i1.Column> get columns => [
    id,
    lostItemId,
    foundItemId,
    loserUserId,
    finderUserId,
    matchRequestId,
    confirmedAt,
    notes,
  ];
}

class MatchConfirmationInclude extends _i1.IncludeObject {
  MatchConfirmationInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => MatchConfirmation.t;
}

class MatchConfirmationIncludeList extends _i1.IncludeList {
  MatchConfirmationIncludeList._({
    _i1.WhereExpressionBuilder<MatchConfirmationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(MatchConfirmation.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => MatchConfirmation.t;
}

class MatchConfirmationRepository {
  const MatchConfirmationRepository._();

  /// Returns a list of [MatchConfirmation]s matching the given query parameters.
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
  Future<List<MatchConfirmation>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<MatchConfirmationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<MatchConfirmationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<MatchConfirmationTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<MatchConfirmation>(
      where: where?.call(MatchConfirmation.t),
      orderBy: orderBy?.call(MatchConfirmation.t),
      orderByList: orderByList?.call(MatchConfirmation.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [MatchConfirmation] matching the given query parameters.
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
  Future<MatchConfirmation?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<MatchConfirmationTable>? where,
    int? offset,
    _i1.OrderByBuilder<MatchConfirmationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<MatchConfirmationTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<MatchConfirmation>(
      where: where?.call(MatchConfirmation.t),
      orderBy: orderBy?.call(MatchConfirmation.t),
      orderByList: orderByList?.call(MatchConfirmation.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [MatchConfirmation] by its [id] or null if no such row exists.
  Future<MatchConfirmation?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<MatchConfirmation>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [MatchConfirmation]s in the list and returns the inserted rows.
  ///
  /// The returned [MatchConfirmation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<MatchConfirmation>> insert(
    _i1.Session session,
    List<MatchConfirmation> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<MatchConfirmation>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [MatchConfirmation] and returns the inserted row.
  ///
  /// The returned [MatchConfirmation] will have its `id` field set.
  Future<MatchConfirmation> insertRow(
    _i1.Session session,
    MatchConfirmation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<MatchConfirmation>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [MatchConfirmation]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<MatchConfirmation>> update(
    _i1.Session session,
    List<MatchConfirmation> rows, {
    _i1.ColumnSelections<MatchConfirmationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<MatchConfirmation>(
      rows,
      columns: columns?.call(MatchConfirmation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MatchConfirmation]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<MatchConfirmation> updateRow(
    _i1.Session session,
    MatchConfirmation row, {
    _i1.ColumnSelections<MatchConfirmationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<MatchConfirmation>(
      row,
      columns: columns?.call(MatchConfirmation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [MatchConfirmation] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<MatchConfirmation?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<MatchConfirmationUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<MatchConfirmation>(
      id,
      columnValues: columnValues(MatchConfirmation.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [MatchConfirmation]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<MatchConfirmation>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<MatchConfirmationUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<MatchConfirmationTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<MatchConfirmationTable>? orderBy,
    _i1.OrderByListBuilder<MatchConfirmationTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<MatchConfirmation>(
      columnValues: columnValues(MatchConfirmation.t.updateTable),
      where: where(MatchConfirmation.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(MatchConfirmation.t),
      orderByList: orderByList?.call(MatchConfirmation.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [MatchConfirmation]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<MatchConfirmation>> delete(
    _i1.Session session,
    List<MatchConfirmation> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<MatchConfirmation>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [MatchConfirmation].
  Future<MatchConfirmation> deleteRow(
    _i1.Session session,
    MatchConfirmation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<MatchConfirmation>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<MatchConfirmation>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<MatchConfirmationTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<MatchConfirmation>(
      where: where(MatchConfirmation.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<MatchConfirmationTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<MatchConfirmation>(
      where: where?.call(MatchConfirmation.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
