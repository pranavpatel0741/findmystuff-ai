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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class Claim implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Claim._({
    this.id,
    required this.itemId,
    required this.claimerId,
    required this.status,
    required this.notes,
    this.description,
    this.proofPhotos,
    this.contactEmail,
    this.contactPhone,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
  });

  factory Claim({
    int? id,
    required int itemId,
    required int claimerId,
    required _i2.ClaimStatus status,
    required String notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ClaimImpl;

  factory Claim.fromJson(Map<String, dynamic> jsonSerialization) {
    return Claim(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      claimerId: jsonSerialization['claimerId'] as int,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      notes: jsonSerialization['notes'] as String,
      description: jsonSerialization['description'] as String?,
      proofPhotos: jsonSerialization['proofPhotos'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['proofPhotos'],
            ),
      contactEmail: jsonSerialization['contactEmail'] as String?,
      contactPhone: jsonSerialization['contactPhone'] as String?,
      rejectionReason: jsonSerialization['rejectionReason'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ClaimTable();

  static const db = ClaimRepository._();

  @override
  int? id;

  int itemId;

  int claimerId;

  _i2.ClaimStatus status;

  String notes;

  String? description;

  List<String>? proofPhotos;

  String? contactEmail;

  String? contactPhone;

  String? rejectionReason;

  DateTime? createdAt;

  DateTime? updatedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Claim copyWith({
    int? id,
    int? itemId,
    int? claimerId,
    _i2.ClaimStatus? status,
    String? notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Claim',
      if (id != null) 'id': id,
      'itemId': itemId,
      'claimerId': claimerId,
      'status': status.toJson(),
      'notes': notes,
      if (description != null) 'description': description,
      if (proofPhotos != null) 'proofPhotos': proofPhotos?.toJson(),
      if (contactEmail != null) 'contactEmail': contactEmail,
      if (contactPhone != null) 'contactPhone': contactPhone,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Claim',
      if (id != null) 'id': id,
      'itemId': itemId,
      'claimerId': claimerId,
      'status': status.toJson(),
      'notes': notes,
      if (description != null) 'description': description,
      if (proofPhotos != null) 'proofPhotos': proofPhotos?.toJson(),
      if (contactEmail != null) 'contactEmail': contactEmail,
      if (contactPhone != null) 'contactPhone': contactPhone,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
    };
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
    required int claimerId,
    required _i2.ClaimStatus status,
    required String notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         itemId: itemId,
         claimerId: claimerId,
         status: status,
         notes: notes,
         description: description,
         proofPhotos: proofPhotos,
         contactEmail: contactEmail,
         contactPhone: contactPhone,
         rejectionReason: rejectionReason,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Claim copyWith({
    Object? id = _Undefined,
    int? itemId,
    int? claimerId,
    _i2.ClaimStatus? status,
    String? notes,
    Object? description = _Undefined,
    Object? proofPhotos = _Undefined,
    Object? contactEmail = _Undefined,
    Object? contactPhone = _Undefined,
    Object? rejectionReason = _Undefined,
    Object? createdAt = _Undefined,
    Object? updatedAt = _Undefined,
  }) {
    return Claim(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      claimerId: claimerId ?? this.claimerId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      description: description is String? ? description : this.description,
      proofPhotos: proofPhotos is List<String>?
          ? proofPhotos
          : this.proofPhotos?.map((e0) => e0).toList(),
      contactEmail: contactEmail is String? ? contactEmail : this.contactEmail,
      contactPhone: contactPhone is String? ? contactPhone : this.contactPhone,
      rejectionReason: rejectionReason is String?
          ? rejectionReason
          : this.rejectionReason,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
      updatedAt: updatedAt is DateTime? ? updatedAt : this.updatedAt,
    );
  }
}

class ClaimUpdateTable extends _i1.UpdateTable<ClaimTable> {
  ClaimUpdateTable(super.table);

  _i1.ColumnValue<int, int> itemId(int value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<int, int> claimerId(int value) => _i1.ColumnValue(
    table.claimerId,
    value,
  );

  _i1.ColumnValue<_i2.ClaimStatus, _i2.ClaimStatus> status(
    _i2.ClaimStatus value,
  ) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<String, String> notes(String value) => _i1.ColumnValue(
    table.notes,
    value,
  );

  _i1.ColumnValue<String, String> description(String? value) => _i1.ColumnValue(
    table.description,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> proofPhotos(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.proofPhotos,
    value,
  );

  _i1.ColumnValue<String, String> contactEmail(String? value) =>
      _i1.ColumnValue(
        table.contactEmail,
        value,
      );

  _i1.ColumnValue<String, String> contactPhone(String? value) =>
      _i1.ColumnValue(
        table.contactPhone,
        value,
      );

  _i1.ColumnValue<String, String> rejectionReason(String? value) =>
      _i1.ColumnValue(
        table.rejectionReason,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime? value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.updatedAt,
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
    claimerId = _i1.ColumnInt(
      'claimerId',
      this,
    );
    status = _i1.ColumnEnum(
      'status',
      this,
      _i1.EnumSerialization.byName,
    );
    notes = _i1.ColumnString(
      'notes',
      this,
    );
    description = _i1.ColumnString(
      'description',
      this,
    );
    proofPhotos = _i1.ColumnSerializable<List<String>>(
      'proofPhotos',
      this,
    );
    contactEmail = _i1.ColumnString(
      'contactEmail',
      this,
    );
    contactPhone = _i1.ColumnString(
      'contactPhone',
      this,
    );
    rejectionReason = _i1.ColumnString(
      'rejectionReason',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _i1.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final ClaimUpdateTable updateTable;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnInt claimerId;

  late final _i1.ColumnEnum<_i2.ClaimStatus> status;

  late final _i1.ColumnString notes;

  late final _i1.ColumnString description;

  late final _i1.ColumnSerializable<List<String>> proofPhotos;

  late final _i1.ColumnString contactEmail;

  late final _i1.ColumnString contactPhone;

  late final _i1.ColumnString rejectionReason;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnDateTime updatedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    itemId,
    claimerId,
    status,
    notes,
    description,
    proofPhotos,
    contactEmail,
    contactPhone,
    rejectionReason,
    createdAt,
    updatedAt,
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
