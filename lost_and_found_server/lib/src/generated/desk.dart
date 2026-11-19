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

abstract class Desk implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Desk._({
    this.id,
    required this.name,
    required this.active,
    this.location,
    this.hours,
  });

  factory Desk({
    int? id,
    required String name,
    required bool active,
    String? location,
    String? hours,
  }) = _DeskImpl;

  factory Desk.fromJson(Map<String, dynamic> jsonSerialization) {
    return Desk(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      active: jsonSerialization['active'] as bool,
      location: jsonSerialization['location'] as String?,
      hours: jsonSerialization['hours'] as String?,
    );
  }

  static final t = DeskTable();

  static const db = DeskRepository._();

  @override
  int? id;

  String name;

  bool active;

  String? location;

  String? hours;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Desk]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Desk copyWith({
    int? id,
    String? name,
    bool? active,
    String? location,
    String? hours,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Desk',
      if (id != null) 'id': id,
      'name': name,
      'active': active,
      if (location != null) 'location': location,
      if (hours != null) 'hours': hours,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static DeskInclude include() {
    return DeskInclude._();
  }

  static DeskIncludeList includeList({
    _i1.WhereExpressionBuilder<DeskTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskTable>? orderByList,
    DeskInclude? include,
  }) {
    return DeskIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Desk.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Desk.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeskImpl extends Desk {
  _DeskImpl({
    int? id,
    required String name,
    required bool active,
    String? location,
    String? hours,
  }) : super._(
         id: id,
         name: name,
         active: active,
         location: location,
         hours: hours,
       );

  /// Returns a shallow copy of this [Desk]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Desk copyWith({
    Object? id = _Undefined,
    String? name,
    bool? active,
    Object? location = _Undefined,
    Object? hours = _Undefined,
  }) {
    return Desk(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      active: active ?? this.active,
      location: location is String? ? location : this.location,
      hours: hours is String? ? hours : this.hours,
    );
  }
}

class DeskUpdateTable extends _i1.UpdateTable<DeskTable> {
  DeskUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<bool, bool> active(bool value) => _i1.ColumnValue(
    table.active,
    value,
  );

  _i1.ColumnValue<String, String> location(String? value) => _i1.ColumnValue(
    table.location,
    value,
  );

  _i1.ColumnValue<String, String> hours(String? value) => _i1.ColumnValue(
    table.hours,
    value,
  );
}

class DeskTable extends _i1.Table<int?> {
  DeskTable({super.tableRelation}) : super(tableName: 'desk') {
    updateTable = DeskUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    active = _i1.ColumnBool(
      'active',
      this,
    );
    location = _i1.ColumnString(
      'location',
      this,
    );
    hours = _i1.ColumnString(
      'hours',
      this,
    );
  }

  late final DeskUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnBool active;

  late final _i1.ColumnString location;

  late final _i1.ColumnString hours;

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    active,
    location,
    hours,
  ];
}

class DeskInclude extends _i1.IncludeObject {
  DeskInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Desk.t;
}

class DeskIncludeList extends _i1.IncludeList {
  DeskIncludeList._({
    _i1.WhereExpressionBuilder<DeskTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Desk.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Desk.t;
}

class DeskRepository {
  const DeskRepository._();

  /// Returns a list of [Desk]s matching the given query parameters.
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
  Future<List<Desk>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Desk>(
      where: where?.call(Desk.t),
      orderBy: orderBy?.call(Desk.t),
      orderByList: orderByList?.call(Desk.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Desk] matching the given query parameters.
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
  Future<Desk?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskTable>? where,
    int? offset,
    _i1.OrderByBuilder<DeskTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<DeskTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Desk>(
      where: where?.call(Desk.t),
      orderBy: orderBy?.call(Desk.t),
      orderByList: orderByList?.call(Desk.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Desk] by its [id] or null if no such row exists.
  Future<Desk?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Desk>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Desk]s in the list and returns the inserted rows.
  ///
  /// The returned [Desk]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Desk>> insert(
    _i1.Session session,
    List<Desk> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Desk>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Desk] and returns the inserted row.
  ///
  /// The returned [Desk] will have its `id` field set.
  Future<Desk> insertRow(
    _i1.Session session,
    Desk row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Desk>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Desk]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Desk>> update(
    _i1.Session session,
    List<Desk> rows, {
    _i1.ColumnSelections<DeskTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Desk>(
      rows,
      columns: columns?.call(Desk.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Desk]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Desk> updateRow(
    _i1.Session session,
    Desk row, {
    _i1.ColumnSelections<DeskTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Desk>(
      row,
      columns: columns?.call(Desk.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Desk] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Desk?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<DeskUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Desk>(
      id,
      columnValues: columnValues(Desk.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Desk]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Desk>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<DeskUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<DeskTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<DeskTable>? orderBy,
    _i1.OrderByListBuilder<DeskTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Desk>(
      columnValues: columnValues(Desk.t.updateTable),
      where: where(Desk.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Desk.t),
      orderByList: orderByList?.call(Desk.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Desk]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Desk>> delete(
    _i1.Session session,
    List<Desk> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Desk>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Desk].
  Future<Desk> deleteRow(
    _i1.Session session,
    Desk row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Desk>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Desk>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<DeskTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Desk>(
      where: where(Desk.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<DeskTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Desk>(
      where: where?.call(Desk.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
