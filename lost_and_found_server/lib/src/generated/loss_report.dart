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
import 'loss_field.dart' as _i2;
import 'loss_report_state.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class LossReport
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  LossReport._({
    this.id,
    required this.userId,
    required this.text,
    required this.fields,
    this.lostAt,
    required this.filedAt,
    required this.state,
    this.alertedAt,
    this.closedAt,
    this.purgedAt,
    this.photoKey,
    this.textVector,
    this.imageVector,
    this.embeddingModel,
  });

  factory LossReport({
    int? id,
    required _i1.UuidValue userId,
    required String text,
    required List<_i2.LossField> fields,
    DateTime? lostAt,
    required DateTime filedAt,
    required _i3.LossReportState state,
    DateTime? alertedAt,
    DateTime? closedAt,
    DateTime? purgedAt,
    String? photoKey,
    List<double>? textVector,
    List<double>? imageVector,
    String? embeddingModel,
  }) = _LossReportImpl;

  factory LossReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return LossReport(
      id: jsonSerialization['id'] as int?,
      userId: _i1.UuidValueJsonExtension.fromJson(jsonSerialization['userId']),
      text: jsonSerialization['text'] as String,
      fields: _i4.Protocol().deserialize<List<_i2.LossField>>(
        jsonSerialization['fields'],
      ),
      lostAt: jsonSerialization['lostAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lostAt']),
      filedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['filedAt']),
      state: _i3.LossReportState.fromJson(
        (jsonSerialization['state'] as String),
      ),
      alertedAt: jsonSerialization['alertedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['alertedAt']),
      closedAt: jsonSerialization['closedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['closedAt']),
      purgedAt: jsonSerialization['purgedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['purgedAt']),
      photoKey: jsonSerialization['photoKey'] as String?,
      textVector: jsonSerialization['textVector'] == null
          ? null
          : _i4.Protocol().deserialize<List<double>>(
              jsonSerialization['textVector'],
            ),
      imageVector: jsonSerialization['imageVector'] == null
          ? null
          : _i4.Protocol().deserialize<List<double>>(
              jsonSerialization['imageVector'],
            ),
      embeddingModel: jsonSerialization['embeddingModel'] as String?,
    );
  }

  static final t = LossReportTable();

  static const db = LossReportRepository._();

  @override
  int? id;

  _i1.UuidValue userId;

  String text;

  List<_i2.LossField> fields;

  DateTime? lostAt;

  DateTime filedAt;

  _i3.LossReportState state;

  DateTime? alertedAt;

  DateTime? closedAt;

  DateTime? purgedAt;

  String? photoKey;

  List<double>? textVector;

  List<double>? imageVector;

  String? embeddingModel;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [LossReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LossReport copyWith({
    int? id,
    _i1.UuidValue? userId,
    String? text,
    List<_i2.LossField>? fields,
    DateTime? lostAt,
    DateTime? filedAt,
    _i3.LossReportState? state,
    DateTime? alertedAt,
    DateTime? closedAt,
    DateTime? purgedAt,
    String? photoKey,
    List<double>? textVector,
    List<double>? imageVector,
    String? embeddingModel,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LossReport',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'text': text,
      'fields': fields.toJson(valueToJson: (v) => v.toJson()),
      if (lostAt != null) 'lostAt': lostAt?.toJson(),
      'filedAt': filedAt.toJson(),
      'state': state.toJson(),
      if (alertedAt != null) 'alertedAt': alertedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
      if (purgedAt != null) 'purgedAt': purgedAt?.toJson(),
      if (photoKey != null) 'photoKey': photoKey,
      if (textVector != null) 'textVector': textVector?.toJson(),
      if (imageVector != null) 'imageVector': imageVector?.toJson(),
      if (embeddingModel != null) 'embeddingModel': embeddingModel,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LossReport',
      if (id != null) 'id': id,
      'userId': userId.toJson(),
      'text': text,
      'fields': fields.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (lostAt != null) 'lostAt': lostAt?.toJson(),
      'filedAt': filedAt.toJson(),
      'state': state.toJson(),
      if (alertedAt != null) 'alertedAt': alertedAt?.toJson(),
      if (closedAt != null) 'closedAt': closedAt?.toJson(),
    };
  }

  static LossReportInclude include() {
    return LossReportInclude._();
  }

  static LossReportIncludeList includeList({
    _i1.WhereExpressionBuilder<LossReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LossReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LossReportTable>? orderByList,
    LossReportInclude? include,
  }) {
    return LossReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LossReport.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(LossReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LossReportImpl extends LossReport {
  _LossReportImpl({
    int? id,
    required _i1.UuidValue userId,
    required String text,
    required List<_i2.LossField> fields,
    DateTime? lostAt,
    required DateTime filedAt,
    required _i3.LossReportState state,
    DateTime? alertedAt,
    DateTime? closedAt,
    DateTime? purgedAt,
    String? photoKey,
    List<double>? textVector,
    List<double>? imageVector,
    String? embeddingModel,
  }) : super._(
         id: id,
         userId: userId,
         text: text,
         fields: fields,
         lostAt: lostAt,
         filedAt: filedAt,
         state: state,
         alertedAt: alertedAt,
         closedAt: closedAt,
         purgedAt: purgedAt,
         photoKey: photoKey,
         textVector: textVector,
         imageVector: imageVector,
         embeddingModel: embeddingModel,
       );

  /// Returns a shallow copy of this [LossReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LossReport copyWith({
    Object? id = _Undefined,
    _i1.UuidValue? userId,
    String? text,
    List<_i2.LossField>? fields,
    Object? lostAt = _Undefined,
    DateTime? filedAt,
    _i3.LossReportState? state,
    Object? alertedAt = _Undefined,
    Object? closedAt = _Undefined,
    Object? purgedAt = _Undefined,
    Object? photoKey = _Undefined,
    Object? textVector = _Undefined,
    Object? imageVector = _Undefined,
    Object? embeddingModel = _Undefined,
  }) {
    return LossReport(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      text: text ?? this.text,
      fields: fields ?? this.fields.map((e0) => e0.copyWith()).toList(),
      lostAt: lostAt is DateTime? ? lostAt : this.lostAt,
      filedAt: filedAt ?? this.filedAt,
      state: state ?? this.state,
      alertedAt: alertedAt is DateTime? ? alertedAt : this.alertedAt,
      closedAt: closedAt is DateTime? ? closedAt : this.closedAt,
      purgedAt: purgedAt is DateTime? ? purgedAt : this.purgedAt,
      photoKey: photoKey is String? ? photoKey : this.photoKey,
      textVector: textVector is List<double>?
          ? textVector
          : this.textVector?.map((e0) => e0).toList(),
      imageVector: imageVector is List<double>?
          ? imageVector
          : this.imageVector?.map((e0) => e0).toList(),
      embeddingModel: embeddingModel is String?
          ? embeddingModel
          : this.embeddingModel,
    );
  }
}

class LossReportUpdateTable extends _i1.UpdateTable<LossReportTable> {
  LossReportUpdateTable(super.table);

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> userId(_i1.UuidValue value) =>
      _i1.ColumnValue(
        table.userId,
        value,
      );

  _i1.ColumnValue<String, String> text(String value) => _i1.ColumnValue(
    table.text,
    value,
  );

  _i1.ColumnValue<List<_i2.LossField>, List<_i2.LossField>> fields(
    List<_i2.LossField> value,
  ) => _i1.ColumnValue(
    table.fields,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> lostAt(DateTime? value) =>
      _i1.ColumnValue(
        table.lostAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> filedAt(DateTime value) =>
      _i1.ColumnValue(
        table.filedAt,
        value,
      );

  _i1.ColumnValue<_i3.LossReportState, _i3.LossReportState> state(
    _i3.LossReportState value,
  ) => _i1.ColumnValue(
    table.state,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> alertedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.alertedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> closedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.closedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> purgedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.purgedAt,
        value,
      );

  _i1.ColumnValue<String, String> photoKey(String? value) => _i1.ColumnValue(
    table.photoKey,
    value,
  );

  _i1.ColumnValue<List<double>, List<double>> textVector(List<double>? value) =>
      _i1.ColumnValue(
        table.textVector,
        value,
      );

  _i1.ColumnValue<List<double>, List<double>> imageVector(
    List<double>? value,
  ) => _i1.ColumnValue(
    table.imageVector,
    value,
  );

  _i1.ColumnValue<String, String> embeddingModel(String? value) =>
      _i1.ColumnValue(
        table.embeddingModel,
        value,
      );
}

class LossReportTable extends _i1.Table<int?> {
  LossReportTable({super.tableRelation}) : super(tableName: 'loss_report') {
    updateTable = LossReportUpdateTable(this);
    userId = _i1.ColumnUuid(
      'userId',
      this,
    );
    text = _i1.ColumnString(
      'text',
      this,
    );
    fields = _i1.ColumnSerializable<List<_i2.LossField>>(
      'fields',
      this,
    );
    lostAt = _i1.ColumnDateTime(
      'lostAt',
      this,
    );
    filedAt = _i1.ColumnDateTime(
      'filedAt',
      this,
    );
    state = _i1.ColumnEnum(
      'state',
      this,
      _i1.EnumSerialization.byName,
    );
    alertedAt = _i1.ColumnDateTime(
      'alertedAt',
      this,
    );
    closedAt = _i1.ColumnDateTime(
      'closedAt',
      this,
    );
    purgedAt = _i1.ColumnDateTime(
      'purgedAt',
      this,
    );
    photoKey = _i1.ColumnString(
      'photoKey',
      this,
    );
    textVector = _i1.ColumnSerializable<List<double>>(
      'textVector',
      this,
    );
    imageVector = _i1.ColumnSerializable<List<double>>(
      'imageVector',
      this,
    );
    embeddingModel = _i1.ColumnString(
      'embeddingModel',
      this,
    );
  }

  late final LossReportUpdateTable updateTable;

  late final _i1.ColumnUuid userId;

  late final _i1.ColumnString text;

  late final _i1.ColumnSerializable<List<_i2.LossField>> fields;

  late final _i1.ColumnDateTime lostAt;

  late final _i1.ColumnDateTime filedAt;

  late final _i1.ColumnEnum<_i3.LossReportState> state;

  late final _i1.ColumnDateTime alertedAt;

  late final _i1.ColumnDateTime closedAt;

  late final _i1.ColumnDateTime purgedAt;

  late final _i1.ColumnString photoKey;

  late final _i1.ColumnSerializable<List<double>> textVector;

  late final _i1.ColumnSerializable<List<double>> imageVector;

  late final _i1.ColumnString embeddingModel;

  @override
  List<_i1.Column> get columns => [
    id,
    userId,
    text,
    fields,
    lostAt,
    filedAt,
    state,
    alertedAt,
    closedAt,
    purgedAt,
    photoKey,
    textVector,
    imageVector,
    embeddingModel,
  ];
}

class LossReportInclude extends _i1.IncludeObject {
  LossReportInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => LossReport.t;
}

class LossReportIncludeList extends _i1.IncludeList {
  LossReportIncludeList._({
    _i1.WhereExpressionBuilder<LossReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LossReport.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => LossReport.t;
}

class LossReportRepository {
  const LossReportRepository._();

  /// Returns a list of [LossReport]s matching the given query parameters.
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
  Future<List<LossReport>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<LossReportTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LossReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LossReportTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<LossReport>(
      where: where?.call(LossReport.t),
      orderBy: orderBy?.call(LossReport.t),
      orderByList: orderByList?.call(LossReport.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [LossReport] matching the given query parameters.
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
  Future<LossReport?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<LossReportTable>? where,
    int? offset,
    _i1.OrderByBuilder<LossReportTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<LossReportTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<LossReport>(
      where: where?.call(LossReport.t),
      orderBy: orderBy?.call(LossReport.t),
      orderByList: orderByList?.call(LossReport.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [LossReport] by its [id] or null if no such row exists.
  Future<LossReport?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<LossReport>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [LossReport]s in the list and returns the inserted rows.
  ///
  /// The returned [LossReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<LossReport>> insert(
    _i1.Session session,
    List<LossReport> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<LossReport>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [LossReport] and returns the inserted row.
  ///
  /// The returned [LossReport] will have its `id` field set.
  Future<LossReport> insertRow(
    _i1.Session session,
    LossReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<LossReport>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [LossReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<LossReport>> update(
    _i1.Session session,
    List<LossReport> rows, {
    _i1.ColumnSelections<LossReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<LossReport>(
      rows,
      columns: columns?.call(LossReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LossReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LossReport> updateRow(
    _i1.Session session,
    LossReport row, {
    _i1.ColumnSelections<LossReportTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<LossReport>(
      row,
      columns: columns?.call(LossReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LossReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LossReport?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<LossReportUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<LossReport>(
      id,
      columnValues: columnValues(LossReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LossReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<LossReport>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<LossReportUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<LossReportTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<LossReportTable>? orderBy,
    _i1.OrderByListBuilder<LossReportTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<LossReport>(
      columnValues: columnValues(LossReport.t.updateTable),
      where: where(LossReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LossReport.t),
      orderByList: orderByList?.call(LossReport.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [LossReport]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<LossReport>> delete(
    _i1.Session session,
    List<LossReport> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<LossReport>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [LossReport].
  Future<LossReport> deleteRow(
    _i1.Session session,
    LossReport row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LossReport>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<LossReport>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<LossReportTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<LossReport>(
      where: where(LossReport.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<LossReportTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<LossReport>(
      where: where?.call(LossReport.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
