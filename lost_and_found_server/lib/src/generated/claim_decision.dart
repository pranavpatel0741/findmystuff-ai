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

abstract class ClaimDecision
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ClaimDecision._({
    this.id,
    required this.claimId,
    required this.signerId,
    required this.signedAt,
    required this.released,
    required this.tier,
    required this.possessionProof,
    required this.transcript,
    this.reason,
  });

  factory ClaimDecision({
    int? id,
    required int claimId,
    required _i1.UuidValue signerId,
    required DateTime signedAt,
    required bool released,
    required int tier,
    required bool possessionProof,
    required String transcript,
    String? reason,
  }) = _ClaimDecisionImpl;

  factory ClaimDecision.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClaimDecision(
      id: jsonSerialization['id'] as int?,
      claimId: jsonSerialization['claimId'] as int,
      signerId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['signerId'],
      ),
      signedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['signedAt'],
      ),
      released: jsonSerialization['released'] as bool,
      tier: jsonSerialization['tier'] as int,
      possessionProof: jsonSerialization['possessionProof'] as bool,
      transcript: jsonSerialization['transcript'] as String,
      reason: jsonSerialization['reason'] as String?,
    );
  }

  static final t = ClaimDecisionTable();

  static const db = ClaimDecisionRepository._();

  @override
  int? id;

  int claimId;

  _i1.UuidValue signerId;

  DateTime signedAt;

  bool released;

  int tier;

  bool possessionProof;

  String transcript;

  String? reason;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ClaimDecision]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ClaimDecision copyWith({
    int? id,
    int? claimId,
    _i1.UuidValue? signerId,
    DateTime? signedAt,
    bool? released,
    int? tier,
    bool? possessionProof,
    String? transcript,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClaimDecision',
      if (id != null) 'id': id,
      'claimId': claimId,
      'signerId': signerId.toJson(),
      'signedAt': signedAt.toJson(),
      'released': released,
      'tier': tier,
      'possessionProof': possessionProof,
      'transcript': transcript,
      if (reason != null) 'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ClaimDecisionInclude include() {
    return ClaimDecisionInclude._();
  }

  static ClaimDecisionIncludeList includeList({
    _i1.WhereExpressionBuilder<ClaimDecisionTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimDecisionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimDecisionTable>? orderByList,
    ClaimDecisionInclude? include,
  }) {
    return ClaimDecisionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClaimDecision.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ClaimDecision.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClaimDecisionImpl extends ClaimDecision {
  _ClaimDecisionImpl({
    int? id,
    required int claimId,
    required _i1.UuidValue signerId,
    required DateTime signedAt,
    required bool released,
    required int tier,
    required bool possessionProof,
    required String transcript,
    String? reason,
  }) : super._(
         id: id,
         claimId: claimId,
         signerId: signerId,
         signedAt: signedAt,
         released: released,
         tier: tier,
         possessionProof: possessionProof,
         transcript: transcript,
         reason: reason,
       );

  /// Returns a shallow copy of this [ClaimDecision]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ClaimDecision copyWith({
    Object? id = _Undefined,
    int? claimId,
    _i1.UuidValue? signerId,
    DateTime? signedAt,
    bool? released,
    int? tier,
    bool? possessionProof,
    String? transcript,
    Object? reason = _Undefined,
  }) {
    return ClaimDecision(
      id: id is int? ? id : this.id,
      claimId: claimId ?? this.claimId,
      signerId: signerId ?? this.signerId,
      signedAt: signedAt ?? this.signedAt,
      released: released ?? this.released,
      tier: tier ?? this.tier,
      possessionProof: possessionProof ?? this.possessionProof,
      transcript: transcript ?? this.transcript,
      reason: reason is String? ? reason : this.reason,
    );
  }
}

class ClaimDecisionUpdateTable extends _i1.UpdateTable<ClaimDecisionTable> {
  ClaimDecisionUpdateTable(super.table);

  _i1.ColumnValue<int, int> claimId(int value) => _i1.ColumnValue(
    table.claimId,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> signerId(_i1.UuidValue value) =>
      _i1.ColumnValue(
        table.signerId,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> signedAt(DateTime value) =>
      _i1.ColumnValue(
        table.signedAt,
        value,
      );

  _i1.ColumnValue<bool, bool> released(bool value) => _i1.ColumnValue(
    table.released,
    value,
  );

  _i1.ColumnValue<int, int> tier(int value) => _i1.ColumnValue(
    table.tier,
    value,
  );

  _i1.ColumnValue<bool, bool> possessionProof(bool value) => _i1.ColumnValue(
    table.possessionProof,
    value,
  );

  _i1.ColumnValue<String, String> transcript(String value) => _i1.ColumnValue(
    table.transcript,
    value,
  );

  _i1.ColumnValue<String, String> reason(String? value) => _i1.ColumnValue(
    table.reason,
    value,
  );
}

class ClaimDecisionTable extends _i1.Table<int?> {
  ClaimDecisionTable({super.tableRelation})
    : super(tableName: 'claim_decision') {
    updateTable = ClaimDecisionUpdateTable(this);
    claimId = _i1.ColumnInt(
      'claimId',
      this,
    );
    signerId = _i1.ColumnUuid(
      'signerId',
      this,
    );
    signedAt = _i1.ColumnDateTime(
      'signedAt',
      this,
    );
    released = _i1.ColumnBool(
      'released',
      this,
    );
    tier = _i1.ColumnInt(
      'tier',
      this,
    );
    possessionProof = _i1.ColumnBool(
      'possessionProof',
      this,
    );
    transcript = _i1.ColumnString(
      'transcript',
      this,
    );
    reason = _i1.ColumnString(
      'reason',
      this,
    );
  }

  late final ClaimDecisionUpdateTable updateTable;

  late final _i1.ColumnInt claimId;

  late final _i1.ColumnUuid signerId;

  late final _i1.ColumnDateTime signedAt;

  late final _i1.ColumnBool released;

  late final _i1.ColumnInt tier;

  late final _i1.ColumnBool possessionProof;

  late final _i1.ColumnString transcript;

  late final _i1.ColumnString reason;

  @override
  List<_i1.Column> get columns => [
    id,
    claimId,
    signerId,
    signedAt,
    released,
    tier,
    possessionProof,
    transcript,
    reason,
  ];
}

class ClaimDecisionInclude extends _i1.IncludeObject {
  ClaimDecisionInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => ClaimDecision.t;
}

class ClaimDecisionIncludeList extends _i1.IncludeList {
  ClaimDecisionIncludeList._({
    _i1.WhereExpressionBuilder<ClaimDecisionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ClaimDecision.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ClaimDecision.t;
}

class ClaimDecisionRepository {
  const ClaimDecisionRepository._();

  /// Returns a list of [ClaimDecision]s matching the given query parameters.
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
  Future<List<ClaimDecision>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimDecisionTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimDecisionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimDecisionTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<ClaimDecision>(
      where: where?.call(ClaimDecision.t),
      orderBy: orderBy?.call(ClaimDecision.t),
      orderByList: orderByList?.call(ClaimDecision.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [ClaimDecision] matching the given query parameters.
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
  Future<ClaimDecision?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimDecisionTable>? where,
    int? offset,
    _i1.OrderByBuilder<ClaimDecisionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimDecisionTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<ClaimDecision>(
      where: where?.call(ClaimDecision.t),
      orderBy: orderBy?.call(ClaimDecision.t),
      orderByList: orderByList?.call(ClaimDecision.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [ClaimDecision] by its [id] or null if no such row exists.
  Future<ClaimDecision?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<ClaimDecision>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [ClaimDecision]s in the list and returns the inserted rows.
  ///
  /// The returned [ClaimDecision]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ClaimDecision>> insert(
    _i1.Session session,
    List<ClaimDecision> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ClaimDecision>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ClaimDecision] and returns the inserted row.
  ///
  /// The returned [ClaimDecision] will have its `id` field set.
  Future<ClaimDecision> insertRow(
    _i1.Session session,
    ClaimDecision row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ClaimDecision>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ClaimDecision]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ClaimDecision>> update(
    _i1.Session session,
    List<ClaimDecision> rows, {
    _i1.ColumnSelections<ClaimDecisionTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ClaimDecision>(
      rows,
      columns: columns?.call(ClaimDecision.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ClaimDecision]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ClaimDecision> updateRow(
    _i1.Session session,
    ClaimDecision row, {
    _i1.ColumnSelections<ClaimDecisionTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ClaimDecision>(
      row,
      columns: columns?.call(ClaimDecision.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ClaimDecision] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ClaimDecision?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ClaimDecisionUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ClaimDecision>(
      id,
      columnValues: columnValues(ClaimDecision.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ClaimDecision]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ClaimDecision>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ClaimDecisionUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ClaimDecisionTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimDecisionTable>? orderBy,
    _i1.OrderByListBuilder<ClaimDecisionTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ClaimDecision>(
      columnValues: columnValues(ClaimDecision.t.updateTable),
      where: where(ClaimDecision.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClaimDecision.t),
      orderByList: orderByList?.call(ClaimDecision.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ClaimDecision]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ClaimDecision>> delete(
    _i1.Session session,
    List<ClaimDecision> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ClaimDecision>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ClaimDecision].
  Future<ClaimDecision> deleteRow(
    _i1.Session session,
    ClaimDecision row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ClaimDecision>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ClaimDecision>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ClaimDecisionTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ClaimDecision>(
      where: where(ClaimDecision.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimDecisionTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ClaimDecision>(
      where: where?.call(ClaimDecision.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
