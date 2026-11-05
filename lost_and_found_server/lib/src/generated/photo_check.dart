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
import 'photo_check_status.dart' as _i2;
import 'photo_match.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class PhotoCheck
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  PhotoCheck._({
    this.id,
    required this.claimId,
    this.photoKey,
    this.takenAt,
    required this.addedAt,
    required this.status,
    this.details,
    this.results,
    this.model,
    this.prompt,
    this.checkedAt,
    this.purgedAt,
  });

  factory PhotoCheck({
    int? id,
    required int claimId,
    String? photoKey,
    DateTime? takenAt,
    required DateTime addedAt,
    required _i2.PhotoCheckStatus status,
    List<String>? details,
    List<_i3.PhotoMatch>? results,
    String? model,
    String? prompt,
    DateTime? checkedAt,
    DateTime? purgedAt,
  }) = _PhotoCheckImpl;

  factory PhotoCheck.fromJson(Map<String, dynamic> jsonSerialization) {
    return PhotoCheck(
      id: jsonSerialization['id'] as int?,
      claimId: jsonSerialization['claimId'] as int,
      photoKey: jsonSerialization['photoKey'] as String?,
      takenAt: jsonSerialization['takenAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['takenAt']),
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
      status: _i2.PhotoCheckStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      details: jsonSerialization['details'] == null
          ? null
          : _i4.Protocol().deserialize<List<String>>(
              jsonSerialization['details'],
            ),
      results: jsonSerialization['results'] == null
          ? null
          : _i4.Protocol().deserialize<List<_i3.PhotoMatch>>(
              jsonSerialization['results'],
            ),
      model: jsonSerialization['model'] as String?,
      prompt: jsonSerialization['prompt'] as String?,
      checkedAt: jsonSerialization['checkedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['checkedAt']),
      purgedAt: jsonSerialization['purgedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['purgedAt']),
    );
  }

  static final t = PhotoCheckTable();

  static const db = PhotoCheckRepository._();

  @override
  int? id;

  int claimId;

  String? photoKey;

  DateTime? takenAt;

  DateTime addedAt;

  _i2.PhotoCheckStatus status;

  List<String>? details;

  List<_i3.PhotoMatch>? results;

  String? model;

  String? prompt;

  DateTime? checkedAt;

  DateTime? purgedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [PhotoCheck]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PhotoCheck copyWith({
    int? id,
    int? claimId,
    String? photoKey,
    DateTime? takenAt,
    DateTime? addedAt,
    _i2.PhotoCheckStatus? status,
    List<String>? details,
    List<_i3.PhotoMatch>? results,
    String? model,
    String? prompt,
    DateTime? checkedAt,
    DateTime? purgedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PhotoCheck',
      if (id != null) 'id': id,
      'claimId': claimId,
      if (photoKey != null) 'photoKey': photoKey,
      if (takenAt != null) 'takenAt': takenAt?.toJson(),
      'addedAt': addedAt.toJson(),
      'status': status.toJson(),
      if (details != null) 'details': details?.toJson(),
      if (results != null)
        'results': results?.toJson(valueToJson: (v) => v.toJson()),
      if (model != null) 'model': model,
      if (prompt != null) 'prompt': prompt,
      if (checkedAt != null) 'checkedAt': checkedAt?.toJson(),
      if (purgedAt != null) 'purgedAt': purgedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PhotoCheckInclude include() {
    return PhotoCheckInclude._();
  }

  static PhotoCheckIncludeList includeList({
    _i1.WhereExpressionBuilder<PhotoCheckTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PhotoCheckTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PhotoCheckTable>? orderByList,
    PhotoCheckInclude? include,
  }) {
    return PhotoCheckIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PhotoCheck.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(PhotoCheck.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PhotoCheckImpl extends PhotoCheck {
  _PhotoCheckImpl({
    int? id,
    required int claimId,
    String? photoKey,
    DateTime? takenAt,
    required DateTime addedAt,
    required _i2.PhotoCheckStatus status,
    List<String>? details,
    List<_i3.PhotoMatch>? results,
    String? model,
    String? prompt,
    DateTime? checkedAt,
    DateTime? purgedAt,
  }) : super._(
         id: id,
         claimId: claimId,
         photoKey: photoKey,
         takenAt: takenAt,
         addedAt: addedAt,
         status: status,
         details: details,
         results: results,
         model: model,
         prompt: prompt,
         checkedAt: checkedAt,
         purgedAt: purgedAt,
       );

  /// Returns a shallow copy of this [PhotoCheck]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PhotoCheck copyWith({
    Object? id = _Undefined,
    int? claimId,
    Object? photoKey = _Undefined,
    Object? takenAt = _Undefined,
    DateTime? addedAt,
    _i2.PhotoCheckStatus? status,
    Object? details = _Undefined,
    Object? results = _Undefined,
    Object? model = _Undefined,
    Object? prompt = _Undefined,
    Object? checkedAt = _Undefined,
    Object? purgedAt = _Undefined,
  }) {
    return PhotoCheck(
      id: id is int? ? id : this.id,
      claimId: claimId ?? this.claimId,
      photoKey: photoKey is String? ? photoKey : this.photoKey,
      takenAt: takenAt is DateTime? ? takenAt : this.takenAt,
      addedAt: addedAt ?? this.addedAt,
      status: status ?? this.status,
      details: details is List<String>?
          ? details
          : this.details?.map((e0) => e0).toList(),
      results: results is List<_i3.PhotoMatch>?
          ? results
          : this.results?.map((e0) => e0).toList(),
      model: model is String? ? model : this.model,
      prompt: prompt is String? ? prompt : this.prompt,
      checkedAt: checkedAt is DateTime? ? checkedAt : this.checkedAt,
      purgedAt: purgedAt is DateTime? ? purgedAt : this.purgedAt,
    );
  }
}

class PhotoCheckUpdateTable extends _i1.UpdateTable<PhotoCheckTable> {
  PhotoCheckUpdateTable(super.table);

  _i1.ColumnValue<int, int> claimId(int value) => _i1.ColumnValue(
    table.claimId,
    value,
  );

  _i1.ColumnValue<String, String> photoKey(String? value) => _i1.ColumnValue(
    table.photoKey,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> takenAt(DateTime? value) =>
      _i1.ColumnValue(
        table.takenAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> addedAt(DateTime value) =>
      _i1.ColumnValue(
        table.addedAt,
        value,
      );

  _i1.ColumnValue<_i2.PhotoCheckStatus, _i2.PhotoCheckStatus> status(
    _i2.PhotoCheckStatus value,
  ) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> details(List<String>? value) =>
      _i1.ColumnValue(
        table.details,
        value,
      );

  _i1.ColumnValue<List<_i3.PhotoMatch>, List<_i3.PhotoMatch>> results(
    List<_i3.PhotoMatch>? value,
  ) => _i1.ColumnValue(
    table.results,
    value,
  );

  _i1.ColumnValue<String, String> model(String? value) => _i1.ColumnValue(
    table.model,
    value,
  );

  _i1.ColumnValue<String, String> prompt(String? value) => _i1.ColumnValue(
    table.prompt,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> checkedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.checkedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> purgedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.purgedAt,
        value,
      );
}

class PhotoCheckTable extends _i1.Table<int?> {
  PhotoCheckTable({super.tableRelation}) : super(tableName: 'photo_check') {
    updateTable = PhotoCheckUpdateTable(this);
    claimId = _i1.ColumnInt(
      'claimId',
      this,
    );
    photoKey = _i1.ColumnString(
      'photoKey',
      this,
    );
    takenAt = _i1.ColumnDateTime(
      'takenAt',
      this,
    );
    addedAt = _i1.ColumnDateTime(
      'addedAt',
      this,
    );
    status = _i1.ColumnEnum(
      'status',
      this,
      _i1.EnumSerialization.byName,
    );
    details = _i1.ColumnSerializable<List<String>>(
      'details',
      this,
    );
    results = _i1.ColumnSerializable<List<_i3.PhotoMatch>>(
      'results',
      this,
    );
    model = _i1.ColumnString(
      'model',
      this,
    );
    prompt = _i1.ColumnString(
      'prompt',
      this,
    );
    checkedAt = _i1.ColumnDateTime(
      'checkedAt',
      this,
    );
    purgedAt = _i1.ColumnDateTime(
      'purgedAt',
      this,
    );
  }

  late final PhotoCheckUpdateTable updateTable;

  late final _i1.ColumnInt claimId;

  late final _i1.ColumnString photoKey;

  late final _i1.ColumnDateTime takenAt;

  late final _i1.ColumnDateTime addedAt;

  late final _i1.ColumnEnum<_i2.PhotoCheckStatus> status;

  late final _i1.ColumnSerializable<List<String>> details;

  late final _i1.ColumnSerializable<List<_i3.PhotoMatch>> results;

  late final _i1.ColumnString model;

  late final _i1.ColumnString prompt;

  late final _i1.ColumnDateTime checkedAt;

  late final _i1.ColumnDateTime purgedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    claimId,
    photoKey,
    takenAt,
    addedAt,
    status,
    details,
    results,
    model,
    prompt,
    checkedAt,
    purgedAt,
  ];
}

class PhotoCheckInclude extends _i1.IncludeObject {
  PhotoCheckInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => PhotoCheck.t;
}

class PhotoCheckIncludeList extends _i1.IncludeList {
  PhotoCheckIncludeList._({
    _i1.WhereExpressionBuilder<PhotoCheckTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PhotoCheck.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => PhotoCheck.t;
}

class PhotoCheckRepository {
  const PhotoCheckRepository._();

  /// Returns a list of [PhotoCheck]s matching the given query parameters.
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
  Future<List<PhotoCheck>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<PhotoCheckTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PhotoCheckTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PhotoCheckTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<PhotoCheck>(
      where: where?.call(PhotoCheck.t),
      orderBy: orderBy?.call(PhotoCheck.t),
      orderByList: orderByList?.call(PhotoCheck.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [PhotoCheck] matching the given query parameters.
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
  Future<PhotoCheck?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<PhotoCheckTable>? where,
    int? offset,
    _i1.OrderByBuilder<PhotoCheckTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<PhotoCheckTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<PhotoCheck>(
      where: where?.call(PhotoCheck.t),
      orderBy: orderBy?.call(PhotoCheck.t),
      orderByList: orderByList?.call(PhotoCheck.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [PhotoCheck] by its [id] or null if no such row exists.
  Future<PhotoCheck?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<PhotoCheck>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [PhotoCheck]s in the list and returns the inserted rows.
  ///
  /// The returned [PhotoCheck]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<PhotoCheck>> insert(
    _i1.Session session,
    List<PhotoCheck> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<PhotoCheck>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [PhotoCheck] and returns the inserted row.
  ///
  /// The returned [PhotoCheck] will have its `id` field set.
  Future<PhotoCheck> insertRow(
    _i1.Session session,
    PhotoCheck row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<PhotoCheck>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [PhotoCheck]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<PhotoCheck>> update(
    _i1.Session session,
    List<PhotoCheck> rows, {
    _i1.ColumnSelections<PhotoCheckTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<PhotoCheck>(
      rows,
      columns: columns?.call(PhotoCheck.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PhotoCheck]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PhotoCheck> updateRow(
    _i1.Session session,
    PhotoCheck row, {
    _i1.ColumnSelections<PhotoCheckTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<PhotoCheck>(
      row,
      columns: columns?.call(PhotoCheck.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PhotoCheck] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PhotoCheck?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<PhotoCheckUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<PhotoCheck>(
      id,
      columnValues: columnValues(PhotoCheck.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PhotoCheck]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<PhotoCheck>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<PhotoCheckUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<PhotoCheckTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<PhotoCheckTable>? orderBy,
    _i1.OrderByListBuilder<PhotoCheckTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<PhotoCheck>(
      columnValues: columnValues(PhotoCheck.t.updateTable),
      where: where(PhotoCheck.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PhotoCheck.t),
      orderByList: orderByList?.call(PhotoCheck.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [PhotoCheck]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<PhotoCheck>> delete(
    _i1.Session session,
    List<PhotoCheck> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<PhotoCheck>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [PhotoCheck].
  Future<PhotoCheck> deleteRow(
    _i1.Session session,
    PhotoCheck row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PhotoCheck>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<PhotoCheck>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<PhotoCheckTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<PhotoCheck>(
      where: where(PhotoCheck.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<PhotoCheckTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<PhotoCheck>(
      where: where?.call(PhotoCheck.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
