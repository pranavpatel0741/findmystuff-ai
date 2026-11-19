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
import 'claim_status.dart' as _i2;
import 'claim_end.dart' as _i3;

abstract class Claim implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Claim._({
    this.id,
    required this.itemId,
    required this.reportId,
    required this.claimantId,
    required this.openedAt,
    required this.status,
    required this.reportPredatesListing,
    required this.retryAllowed,
    this.pickupCode,
    this.collectBy,
    this.collectedAt,
    this.handedOverBy,
    this.pickupRemindedAt,
    this.endedBecause,
  });

  factory Claim({
    int? id,
    required int itemId,
    required int reportId,
    required _i1.UuidValue claimantId,
    required DateTime openedAt,
    required _i2.ClaimStatus status,
    required bool reportPredatesListing,
    required bool retryAllowed,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
    _i1.UuidValue? handedOverBy,
    DateTime? pickupRemindedAt,
    _i3.ClaimEnd? endedBecause,
  }) = _ClaimImpl;

  factory Claim.fromJson(Map<String, dynamic> jsonSerialization) {
    return Claim(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      reportId: jsonSerialization['reportId'] as int,
      claimantId: _i1.UuidValueJsonExtension.fromJson(
        jsonSerialization['claimantId'],
      ),
      openedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['openedAt'],
      ),
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      reportPredatesListing: jsonSerialization['reportPredatesListing'] as bool,
      retryAllowed: jsonSerialization['retryAllowed'] as bool,
      pickupCode: jsonSerialization['pickupCode'] as String?,
      collectBy: jsonSerialization['collectBy'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['collectBy']),
      collectedAt: jsonSerialization['collectedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['collectedAt'],
            ),
      handedOverBy: jsonSerialization['handedOverBy'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(
              jsonSerialization['handedOverBy'],
            ),
      pickupRemindedAt: jsonSerialization['pickupRemindedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['pickupRemindedAt'],
            ),
      endedBecause: jsonSerialization['endedBecause'] == null
          ? null
          : _i3.ClaimEnd.fromJson(
              (jsonSerialization['endedBecause'] as String),
            ),
    );
  }

  static final t = ClaimTable();

  static const db = ClaimRepository._();

  @override
  int? id;

  int itemId;

  int reportId;

  _i1.UuidValue claimantId;

  DateTime openedAt;

  _i2.ClaimStatus status;

  bool reportPredatesListing;

  bool retryAllowed;

  String? pickupCode;

  DateTime? collectBy;

  DateTime? collectedAt;

  _i1.UuidValue? handedOverBy;

  DateTime? pickupRemindedAt;

  _i3.ClaimEnd? endedBecause;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Claim copyWith({
    int? id,
    int? itemId,
    int? reportId,
    _i1.UuidValue? claimantId,
    DateTime? openedAt,
    _i2.ClaimStatus? status,
    bool? reportPredatesListing,
    bool? retryAllowed,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
    _i1.UuidValue? handedOverBy,
    DateTime? pickupRemindedAt,
    _i3.ClaimEnd? endedBecause,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Claim',
      if (id != null) 'id': id,
      'itemId': itemId,
      'reportId': reportId,
      'claimantId': claimantId.toJson(),
      'openedAt': openedAt.toJson(),
      'status': status.toJson(),
      'reportPredatesListing': reportPredatesListing,
      'retryAllowed': retryAllowed,
      if (pickupCode != null) 'pickupCode': pickupCode,
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
      if (handedOverBy != null) 'handedOverBy': handedOverBy?.toJson(),
      if (pickupRemindedAt != null)
        'pickupRemindedAt': pickupRemindedAt?.toJson(),
      if (endedBecause != null) 'endedBecause': endedBecause?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ClaimInclude include() {
    return ClaimInclude._();
  }

  static ClaimIncludeList includeList({
    _i1.WhereExpressionBuilder<ClaimTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimTable>? orderByList,
    ClaimInclude? include,
  }) {
    return ClaimIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Claim.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Claim.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClaimImpl extends Claim {
  _ClaimImpl({
    int? id,
    required int itemId,
    required int reportId,
    required _i1.UuidValue claimantId,
    required DateTime openedAt,
    required _i2.ClaimStatus status,
    required bool reportPredatesListing,
    required bool retryAllowed,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
    _i1.UuidValue? handedOverBy,
    DateTime? pickupRemindedAt,
    _i3.ClaimEnd? endedBecause,
  }) : super._(
         id: id,
         itemId: itemId,
         reportId: reportId,
         claimantId: claimantId,
         openedAt: openedAt,
         status: status,
         reportPredatesListing: reportPredatesListing,
         retryAllowed: retryAllowed,
         pickupCode: pickupCode,
         collectBy: collectBy,
         collectedAt: collectedAt,
         handedOverBy: handedOverBy,
         pickupRemindedAt: pickupRemindedAt,
         endedBecause: endedBecause,
       );

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Claim copyWith({
    Object? id = _Undefined,
    int? itemId,
    int? reportId,
    _i1.UuidValue? claimantId,
    DateTime? openedAt,
    _i2.ClaimStatus? status,
    bool? reportPredatesListing,
    bool? retryAllowed,
    Object? pickupCode = _Undefined,
    Object? collectBy = _Undefined,
    Object? collectedAt = _Undefined,
    Object? handedOverBy = _Undefined,
    Object? pickupRemindedAt = _Undefined,
    Object? endedBecause = _Undefined,
  }) {
    return Claim(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      reportId: reportId ?? this.reportId,
      claimantId: claimantId ?? this.claimantId,
      openedAt: openedAt ?? this.openedAt,
      status: status ?? this.status,
      reportPredatesListing:
          reportPredatesListing ?? this.reportPredatesListing,
      retryAllowed: retryAllowed ?? this.retryAllowed,
      pickupCode: pickupCode is String? ? pickupCode : this.pickupCode,
      collectBy: collectBy is DateTime? ? collectBy : this.collectBy,
      collectedAt: collectedAt is DateTime? ? collectedAt : this.collectedAt,
      handedOverBy: handedOverBy is _i1.UuidValue?
          ? handedOverBy
          : this.handedOverBy,
      pickupRemindedAt: pickupRemindedAt is DateTime?
          ? pickupRemindedAt
          : this.pickupRemindedAt,
      endedBecause: endedBecause is _i3.ClaimEnd?
          ? endedBecause
          : this.endedBecause,
    );
  }
}

class ClaimUpdateTable extends _i1.UpdateTable<ClaimTable> {
  ClaimUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<int, int> reportId(int value) => _i1.ColumnValue(
    table.reportId,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> claimantId(
    _i1.UuidValue value,
  ) => _i1.ColumnValue(
    table.claimantId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> openedAt(DateTime value) =>
      _i1.ColumnValue(
        table.openedAt,
        value,
      );

  _i1.ColumnValue<_i2.ClaimStatus, _i2.ClaimStatus> status(
    _i2.ClaimStatus value,
  ) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<bool, bool> reportPredatesListing(bool value) =>
      _i1.ColumnValue(
        table.reportPredatesListing,
        value,
      );

  _i1.ColumnValue<bool, bool> retryAllowed(bool value) => _i1.ColumnValue(
    table.retryAllowed,
    value,
  );

  _i1.ColumnValue<String, String> pickupCode(String? value) => _i1.ColumnValue(
    table.pickupCode,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> collectBy(DateTime? value) =>
      _i1.ColumnValue(
        table.collectBy,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> collectedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.collectedAt,
        value,
      );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> handedOverBy(
    _i1.UuidValue? value,
  ) => _i1.ColumnValue(
    table.handedOverBy,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> pickupRemindedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.pickupRemindedAt,
        value,
      );

  _i1.ColumnValue<_i3.ClaimEnd, _i3.ClaimEnd> endedBecause(
    _i3.ClaimEnd? value,
  ) => _i1.ColumnValue(
    table.endedBecause,
    value,
  );
}

class ClaimTable extends _i1.Table<int?> {
  ClaimTable({super.tableRelation}) : super(tableName: 'claims') {
    updateTable = ClaimUpdateTable(this);
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    reportId = _i1.ColumnInt(
      'reportId',
      this,
    );
    claimantId = _i1.ColumnUuid(
      'claimantId',
      this,
    );
    openedAt = _i1.ColumnDateTime(
      'openedAt',
      this,
    );
    status = _i1.ColumnEnum(
      'status',
      this,
      _i1.EnumSerialization.byName,
    );
    reportPredatesListing = _i1.ColumnBool(
      'reportPredatesListing',
      this,
    );
    retryAllowed = _i1.ColumnBool(
      'retryAllowed',
      this,
    );
    pickupCode = _i1.ColumnString(
      'pickupCode',
      this,
    );
    collectBy = _i1.ColumnDateTime(
      'collectBy',
      this,
    );
    collectedAt = _i1.ColumnDateTime(
      'collectedAt',
      this,
    );
    handedOverBy = _i1.ColumnUuid(
      'handedOverBy',
      this,
    );
    pickupRemindedAt = _i1.ColumnDateTime(
      'pickupRemindedAt',
      this,
    );
    endedBecause = _i1.ColumnEnum(
      'endedBecause',
      this,
      _i1.EnumSerialization.byName,
    );
  }

  late final ClaimUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnInt reportId;

  late final _i1.ColumnUuid claimantId;

  late final _i1.ColumnDateTime openedAt;

  late final _i1.ColumnEnum<_i2.ClaimStatus> status;

  late final _i1.ColumnBool reportPredatesListing;

  late final _i1.ColumnBool retryAllowed;

  late final _i1.ColumnString pickupCode;

  late final _i1.ColumnDateTime collectBy;

  late final _i1.ColumnDateTime collectedAt;

  late final _i1.ColumnUuid handedOverBy;

  late final _i1.ColumnDateTime pickupRemindedAt;

  late final _i1.ColumnEnum<_i3.ClaimEnd> endedBecause;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    reportId,
    claimantId,
    openedAt,
    status,
    reportPredatesListing,
    retryAllowed,
    pickupCode,
    collectBy,
    collectedAt,
    handedOverBy,
    pickupRemindedAt,
    endedBecause,
  ];
}

class ClaimInclude extends _i1.IncludeObject {
  ClaimInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Claim.t;
}

class ClaimIncludeList extends _i1.IncludeList {
  ClaimIncludeList._({
    _i1.WhereExpressionBuilder<ClaimTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Claim.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Claim.t;
}

class ClaimRepository {
  const ClaimRepository._();

  /// Returns a list of [Claim]s matching the given query parameters.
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
  Future<List<Claim>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Claim>(
      where: where?.call(Claim.t),
      orderBy: orderBy?.call(Claim.t),
      orderByList: orderByList?.call(Claim.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Claim] matching the given query parameters.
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
  Future<Claim?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimTable>? where,
    int? offset,
    _i1.OrderByBuilder<ClaimTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ClaimTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Claim>(
      where: where?.call(Claim.t),
      orderBy: orderBy?.call(Claim.t),
      orderByList: orderByList?.call(Claim.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Claim] by its [id] or null if no such row exists.
  Future<Claim?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Claim>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Claim]s in the list and returns the inserted rows.
  ///
  /// The returned [Claim]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Claim>> insert(
    _i1.Session session,
    List<Claim> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Claim>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Claim] and returns the inserted row.
  ///
  /// The returned [Claim] will have its `id` field set.
  Future<Claim> insertRow(
    _i1.Session session,
    Claim row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Claim>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Claim]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Claim>> update(
    _i1.Session session,
    List<Claim> rows, {
    _i1.ColumnSelections<ClaimTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Claim>(
      rows,
      columns: columns?.call(Claim.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Claim]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Claim> updateRow(
    _i1.Session session,
    Claim row, {
    _i1.ColumnSelections<ClaimTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Claim>(
      row,
      columns: columns?.call(Claim.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Claim] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Claim?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ClaimUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Claim>(
      id,
      columnValues: columnValues(Claim.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Claim]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Claim>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ClaimUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ClaimTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ClaimTable>? orderBy,
    _i1.OrderByListBuilder<ClaimTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Claim>(
      columnValues: columnValues(Claim.t.updateTable),
      where: where(Claim.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Claim.t),
      orderByList: orderByList?.call(Claim.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Claim]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Claim>> delete(
    _i1.Session session,
    List<Claim> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Claim>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Claim].
  Future<Claim> deleteRow(
    _i1.Session session,
    Claim row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Claim>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Claim>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ClaimTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Claim>(
      where: where(Claim.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ClaimTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Claim>(
      where: where?.call(Claim.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
