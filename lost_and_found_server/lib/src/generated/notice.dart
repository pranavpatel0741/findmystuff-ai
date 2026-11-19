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
import 'notice_kind.dart' as _i2;

abstract class Notice implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Notice._({
    this.id,
    required this.userId,
    required this.kind,
    required this.title,
    required this.body,
    this.itemId,
    this.claimId,
    this.reportId,
    this.dedupeKey,
    required this.at,
    this.readAt,
  });

  factory Notice({
    int? id,
    required _i1.UuidValue userId,
    required _i2.NoticeKind kind,
    required String title,
    required String body,
    int? itemId,
    int? claimId,
    int? reportId,
    String? dedupeKey,
    required DateTime at,
    DateTime? readAt,
  }) = _NoticeImpl;

  factory Notice.fromJson(Map<String, dynamic> jsonSerialization) {
    return Notice(
      id: jsonSerialization['id'] as int?,
      userId: _i1.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      kind: _i2.NoticeKind.fromJson((jsonSerialization['kind'] as String)),
      title: jsonSerialization['title'] as String,
      body: jsonSerialization['body'] as String,
      itemId: jsonSerialization['itemId'] as int?,
      claimId: jsonSerialization['claimId'] as int?,
      reportId: jsonSerialization['reportId'] as int?,
      dedupeKey: jsonSerialization['dedupeKey'] as String?,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
      readAt: jsonSerialization['readAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['readAt']),
    );
  }

  static final t = NoticeTable();

  static const db = NoticeRepository._();

  @override
  int? id;

  _i1.UuidValue userId;

  _i2.NoticeKind kind;

  String title;

  String body;

  int? itemId;

  int? claimId;

  int? reportId;

  String? dedupeKey;

  DateTime at;

  DateTime? readAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Notice copyWith({
    int? id,
    _i1.UuidValue? userId,
    _i2.NoticeKind? kind,
    String? title,
    String? body,
    int? itemId,
    int? claimId,
    int? reportId,
    String? dedupeKey,
    DateTime? at,
    DateTime? readAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'kind': kind.toJson(),
      'title': title,
      'body': body,
      if (itemId != null) 'itemId': itemId,
      if (claimId != null) 'claimId': claimId,
      if (reportId != null) 'reportId': reportId,
      if (dedupeKey != null) 'dedupeKey': dedupeKey,
      'at': at.toJson(),
      if (readAt != null) 'readAt': readAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static NoticeInclude include() {
    return NoticeInclude._();
  }

  static NoticeIncludeList includeList({
    _i1.WhereExpressionBuilder<NoticeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<NoticeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<NoticeTable>? orderByList,
    NoticeInclude? include,
  }) {
    return NoticeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Notice.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Notice.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NoticeImpl extends Notice {
  _NoticeImpl({
    int? id,
    required _i1.UuidValue userId,
    required _i2.NoticeKind kind,
    required String title,
    required String body,
    int? itemId,
    int? claimId,
    int? reportId,
    String? dedupeKey,
    required DateTime at,
    DateTime? readAt,
  }) : super._(
         id: id,
         userId: userId,
         kind: kind,
         title: title,
         body: body,
         itemId: itemId,
         claimId: claimId,
         reportId: reportId,
         dedupeKey: dedupeKey,
         at: at,
         readAt: readAt,
       );

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Notice copyWith({
    Object? id = _Undefined,
    _i1.UuidValue? userId,
    _i2.NoticeKind? kind,
    String? title,
    String? body,
    Object? itemId = _Undefined,
    Object? claimId = _Undefined,
    Object? reportId = _Undefined,
    Object? dedupeKey = _Undefined,
    DateTime? at,
    Object? readAt = _Undefined,
  }) {
    return Notice(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      itemId: itemId is int? ? itemId : this.itemId,
      claimId: claimId is int? ? claimId : this.claimId,
      reportId: reportId is int? ? reportId : this.reportId,
      dedupeKey: dedupeKey is String? ? dedupeKey : this.dedupeKey,
      at: at ?? this.at,
      readAt: readAt is DateTime? ? readAt : this.readAt,
    );
  }
}

class NoticeUpdateTable extends _i1.UpdateTable<NoticeTable> {
  NoticeUpdateTable(super.table);

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> userId(_i1.UuidValue value) =>
      _i1.ColumnValue(
        table.userId,
        value,
      );

  _i1.ColumnValue<_i2.NoticeKind, _i2.NoticeKind> kind(_i2.NoticeKind value) =>
      _i1.ColumnValue(
        table.kind,
        value,
      );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<String, String> body(String value) => _i1.ColumnValue(
    table.body,
    value,
  );

  _i1.ColumnValue<int, int> itemId(int? value) => _i1.ColumnValue(
    table.itemId,
    value,
  );

  _i1.ColumnValue<int, int> claimId(int? value) => _i1.ColumnValue(
    table.claimId,
    value,
  );

  _i1.ColumnValue<int, int> reportId(int? value) => _i1.ColumnValue(
    table.reportId,
    value,
  );

  _i1.ColumnValue<String, String> dedupeKey(String? value) => _i1.ColumnValue(
    table.dedupeKey,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> at(DateTime value) => _i1.ColumnValue(
    table.at,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> readAt(DateTime? value) =>
      _i1.ColumnValue(
        table.readAt,
        value,
      );
}

class NoticeTable extends _i1.Table<int?> {
  NoticeTable({super.tableRelation}) : super(tableName: 'notice') {
    updateTable = NoticeUpdateTable(this);
    userId = _i1.ColumnUuid(
      'userId',
      this,
    );
    kind = _i1.ColumnEnum(
      'kind',
      this,
      _i1.EnumSerialization.byName,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    body = _i1.ColumnString(
      'body',
      this,
    );
    itemId = _i1.ColumnInt(
      'itemId',
      this,
    );
    claimId = _i1.ColumnInt(
      'claimId',
      this,
    );
    reportId = _i1.ColumnInt(
      'reportId',
      this,
    );
    dedupeKey = _i1.ColumnString(
      'dedupeKey',
      this,
    );
    at = _i1.ColumnDateTime(
      'at',
      this,
    );
    readAt = _i1.ColumnDateTime(
      'readAt',
      this,
    );
  }

  late final NoticeUpdateTable updateTable;

  late final _i1.ColumnUuid userId;

  late final _i1.ColumnEnum<_i2.NoticeKind> kind;

  late final _i1.ColumnString title;

  late final _i1.ColumnString body;

  late final _i1.ColumnInt itemId;

  late final _i1.ColumnInt claimId;

  late final _i1.ColumnInt reportId;

  late final _i1.ColumnString dedupeKey;

  late final _i1.ColumnDateTime at;

  late final _i1.ColumnDateTime readAt;

  @override
  List<_i1.Column> get columns => [
    id,
    userId,
    kind,
    title,
    body,
    itemId,
    claimId,
    reportId,
    dedupeKey,
    at,
    readAt,
  ];
}

class NoticeInclude extends _i1.IncludeObject {
  NoticeInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Notice.t;
}

class NoticeIncludeList extends _i1.IncludeList {
  NoticeIncludeList._({
    _i1.WhereExpressionBuilder<NoticeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Notice.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Notice.t;
}

class NoticeRepository {
  const NoticeRepository._();

  /// Returns a list of [Notice]s matching the given query parameters.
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
  Future<List<Notice>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<NoticeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<NoticeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<NoticeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Notice>(
      where: where?.call(Notice.t),
      orderBy: orderBy?.call(Notice.t),
      orderByList: orderByList?.call(Notice.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Notice] matching the given query parameters.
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
  Future<Notice?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<NoticeTable>? where,
    int? offset,
    _i1.OrderByBuilder<NoticeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<NoticeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Notice>(
      where: where?.call(Notice.t),
      orderBy: orderBy?.call(Notice.t),
      orderByList: orderByList?.call(Notice.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Notice] by its [id] or null if no such row exists.
  Future<Notice?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Notice>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Notice]s in the list and returns the inserted rows.
  ///
  /// The returned [Notice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Notice>> insert(
    _i1.Session session,
    List<Notice> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Notice>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Notice] and returns the inserted row.
  ///
  /// The returned [Notice] will have its `id` field set.
  Future<Notice> insertRow(
    _i1.Session session,
    Notice row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Notice>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Notice]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Notice>> update(
    _i1.Session session,
    List<Notice> rows, {
    _i1.ColumnSelections<NoticeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Notice>(
      rows,
      columns: columns?.call(Notice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Notice]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Notice> updateRow(
    _i1.Session session,
    Notice row, {
    _i1.ColumnSelections<NoticeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Notice>(
      row,
      columns: columns?.call(Notice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Notice] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Notice?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<NoticeUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Notice>(
      id,
      columnValues: columnValues(Notice.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Notice]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Notice>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<NoticeUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<NoticeTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<NoticeTable>? orderBy,
    _i1.OrderByListBuilder<NoticeTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Notice>(
      columnValues: columnValues(Notice.t.updateTable),
      where: where(Notice.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Notice.t),
      orderByList: orderByList?.call(Notice.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Notice]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Notice>> delete(
    _i1.Session session,
    List<Notice> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Notice>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Notice].
  Future<Notice> deleteRow(
    _i1.Session session,
    Notice row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Notice>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Notice>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<NoticeTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Notice>(
      where: where(Notice.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<NoticeTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Notice>(
      where: where?.call(Notice.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
