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
import 'item_type.dart' as _i2;
import 'item_status.dart' as _i3;
import 'intake_flag.dart' as _i4;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i5;

abstract class Item implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Item._({
    this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.bin,
    required this.dateLostFound,
    required this.status,
    this.reporterId,
    this.deskId,
    this.imageUrls,
    this.flags,
    this.intakeMillis,
    this.firstPublicVisibility,
    this.purgedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory Item({
    int? id,
    required _i2.ItemType type,
    required String title,
    required String description,
    required String category,
    required String location,
    String? bin,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ItemImpl;

  factory Item.fromJson(Map<String, dynamic> jsonSerialization) {
    return Item(
      id: jsonSerialization['id'] as int?,
      type: _i2.ItemType.fromJson((jsonSerialization['type'] as String)),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      bin: jsonSerialization['bin'] as String?,
      dateLostFound: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['dateLostFound'],
      ),
      status: _i3.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      reporterId: jsonSerialization['reporterId'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(
              jsonSerialization['reporterId'],
            ),
      deskId: jsonSerialization['deskId'] as int?,
      imageUrls: jsonSerialization['imageUrls'] == null
          ? null
          : _i5.Protocol().deserialize<List<String>>(
              jsonSerialization['imageUrls'],
            ),
      flags: jsonSerialization['flags'] == null
          ? null
          : _i5.Protocol().deserialize<List<_i4.IntakeFlag>>(
              jsonSerialization['flags'],
            ),
      intakeMillis: jsonSerialization['intakeMillis'] as int?,
      firstPublicVisibility: jsonSerialization['firstPublicVisibility'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstPublicVisibility'],
            ),
      purgedAt: jsonSerialization['purgedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['purgedAt']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ItemTable();

  static const db = ItemRepository._();

  @override
  int? id;

  _i2.ItemType type;

  String title;

  String description;

  String category;

  String location;

  String? bin;

  DateTime dateLostFound;

  _i3.ItemStatus status;

  _i1.UuidValue? reporterId;

  int? deskId;

  List<String>? imageUrls;

  List<_i4.IntakeFlag>? flags;

  int? intakeMillis;

  DateTime? firstPublicVisibility;

  DateTime? purgedAt;

  DateTime? createdAt;

  DateTime? updatedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Item]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Item copyWith({
    int? id,
    _i2.ItemType? type,
    String? title,
    String? description,
    String? category,
    String? location,
    String? bin,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Item',
      if (id != null) 'id': id,
      'type': type.toJson(),
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      if (bin != null) 'bin': bin,
      'dateLostFound': dateLostFound.toJson(),
      'status': status.toJson(),
      if (reporterId != null) 'reporterId': reporterId?.toJson(),
      if (deskId != null) 'deskId': deskId,
      if (imageUrls != null) 'imageUrls': imageUrls?.toJson(),
      if (flags != null) 'flags': flags?.toJson(valueToJson: (v) => v.toJson()),
      if (intakeMillis != null) 'intakeMillis': intakeMillis,
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (purgedAt != null) 'purgedAt': purgedAt?.toJson(),
      if (createdAt != null) 'createdAt': createdAt?.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Item',
      if (id != null) 'id': id,
      'type': type.toJson(),
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      if (bin != null) 'bin': bin,
      'dateLostFound': dateLostFound.toJson(),
      'status': status.toJson(),
      if (reporterId != null) 'reporterId': reporterId?.toJson(),
      if (deskId != null) 'deskId': deskId,
      if (imageUrls != null) 'imageUrls': imageUrls?.toJson(),
      if (flags != null) 'flags': flags?.toJson(valueToJson: (v) => v.toJson()),
      if (intakeMillis != null) 'intakeMillis': intakeMillis,
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (purgedAt != null) 'purgedAt': purgedAt?.toJson(),
    };
  }

  static ItemInclude include() {
    return ItemInclude._();
  }

  static ItemIncludeList includeList({
    _i1.WhereExpressionBuilder<ItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemTable>? orderByList,
    ItemInclude? include,
  }) {
    return ItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Item.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Item.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemImpl extends Item {
  _ItemImpl({
    int? id,
    required _i2.ItemType type,
    required String title,
    required String description,
    required String category,
    required String location,
    String? bin,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         type: type,
         title: title,
         description: description,
         category: category,
         location: location,
         bin: bin,
         dateLostFound: dateLostFound,
         status: status,
         reporterId: reporterId,
         deskId: deskId,
         imageUrls: imageUrls,
         flags: flags,
         intakeMillis: intakeMillis,
         firstPublicVisibility: firstPublicVisibility,
         purgedAt: purgedAt,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Item]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Item copyWith({
    Object? id = _Undefined,
    _i2.ItemType? type,
    String? title,
    String? description,
    String? category,
    String? location,
    Object? bin = _Undefined,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    Object? reporterId = _Undefined,
    Object? deskId = _Undefined,
    Object? imageUrls = _Undefined,
    Object? flags = _Undefined,
    Object? intakeMillis = _Undefined,
    Object? firstPublicVisibility = _Undefined,
    Object? purgedAt = _Undefined,
    Object? createdAt = _Undefined,
    Object? updatedAt = _Undefined,
  }) {
    return Item(
      id: id is int? ? id : this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      bin: bin is String? ? bin : this.bin,
      dateLostFound: dateLostFound ?? this.dateLostFound,
      status: status ?? this.status,
      reporterId: reporterId is _i1.UuidValue? ? reporterId : this.reporterId,
      deskId: deskId is int? ? deskId : this.deskId,
      imageUrls: imageUrls is List<String>?
          ? imageUrls
          : this.imageUrls?.map((e0) => e0).toList(),
      flags: flags is List<_i4.IntakeFlag>?
          ? flags
          : this.flags?.map((e0) => e0).toList(),
      intakeMillis: intakeMillis is int? ? intakeMillis : this.intakeMillis,
      firstPublicVisibility: firstPublicVisibility is DateTime?
          ? firstPublicVisibility
          : this.firstPublicVisibility,
      purgedAt: purgedAt is DateTime? ? purgedAt : this.purgedAt,
      createdAt: createdAt is DateTime? ? createdAt : this.createdAt,
      updatedAt: updatedAt is DateTime? ? updatedAt : this.updatedAt,
    );
  }
}

class ItemUpdateTable extends _i1.UpdateTable<ItemTable> {
  ItemUpdateTable(super.table);

  _i1.ColumnValue<_i2.ItemType, _i2.ItemType> type(_i2.ItemType value) =>
      _i1.ColumnValue(
        table.type,
        value,
      );

  _i1.ColumnValue<String, String> title(String value) => _i1.ColumnValue(
    table.title,
    value,
  );

  _i1.ColumnValue<String, String> description(String value) => _i1.ColumnValue(
    table.description,
    value,
  );

  _i1.ColumnValue<String, String> category(String value) => _i1.ColumnValue(
    table.category,
    value,
  );

  _i1.ColumnValue<String, String> location(String value) => _i1.ColumnValue(
    table.location,
    value,
  );

  _i1.ColumnValue<String, String> bin(String? value) => _i1.ColumnValue(
    table.bin,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> dateLostFound(DateTime value) =>
      _i1.ColumnValue(
        table.dateLostFound,
        value,
      );

  _i1.ColumnValue<_i3.ItemStatus, _i3.ItemStatus> status(
    _i3.ItemStatus value,
  ) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<_i1.UuidValue, _i1.UuidValue> reporterId(
    _i1.UuidValue? value,
  ) => _i1.ColumnValue(
    table.reporterId,
    value,
  );

  _i1.ColumnValue<int, int> deskId(int? value) => _i1.ColumnValue(
    table.deskId,
    value,
  );

  _i1.ColumnValue<List<_i4.IntakeFlag>, List<_i4.IntakeFlag>> flags(
    List<_i4.IntakeFlag>? value,
  ) => _i1.ColumnValue(
    table.flags,
    value,
  );

  _i1.ColumnValue<int, int> intakeMillis(int? value) => _i1.ColumnValue(
    table.intakeMillis,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> firstPublicVisibility(DateTime? value) =>
      _i1.ColumnValue(
        table.firstPublicVisibility,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> purgedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.purgedAt,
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

class ItemTable extends _i1.Table<int?> {
  ItemTable({super.tableRelation}) : super(tableName: 'items') {
    updateTable = ItemUpdateTable(this);
    type = _i1.ColumnEnum(
      'type',
      this,
      _i1.EnumSerialization.byName,
    );
    title = _i1.ColumnString(
      'title',
      this,
    );
    description = _i1.ColumnString(
      'description',
      this,
    );
    category = _i1.ColumnString(
      'category',
      this,
    );
    location = _i1.ColumnString(
      'location',
      this,
    );
    bin = _i1.ColumnString(
      'bin',
      this,
    );
    dateLostFound = _i1.ColumnDateTime(
      'dateLostFound',
      this,
    );
    status = _i1.ColumnEnum(
      'status',
      this,
      _i1.EnumSerialization.byName,
    );
    reporterId = _i1.ColumnUuid(
      'reporterId',
      this,
    );
    deskId = _i1.ColumnInt(
      'deskId',
      this,
    );
    flags = _i1.ColumnSerializable<List<_i4.IntakeFlag>>(
      'flags',
      this,
    );
    intakeMillis = _i1.ColumnInt(
      'intakeMillis',
      this,
    );
    firstPublicVisibility = _i1.ColumnDateTime(
      'firstPublicVisibility',
      this,
    );
    purgedAt = _i1.ColumnDateTime(
      'purgedAt',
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

  late final ItemUpdateTable updateTable;

  late final _i1.ColumnEnum<_i2.ItemType> type;

  late final _i1.ColumnString title;

  late final _i1.ColumnString description;

  late final _i1.ColumnString category;

  late final _i1.ColumnString location;

  late final _i1.ColumnString bin;

  late final _i1.ColumnDateTime dateLostFound;

  late final _i1.ColumnEnum<_i3.ItemStatus> status;

  late final _i1.ColumnUuid reporterId;

  late final _i1.ColumnInt deskId;

  late final _i1.ColumnSerializable<List<_i4.IntakeFlag>> flags;

  late final _i1.ColumnInt intakeMillis;

  late final _i1.ColumnDateTime firstPublicVisibility;

  late final _i1.ColumnDateTime purgedAt;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnDateTime updatedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    type,
    title,
    description,
    category,
    location,
    bin,
    dateLostFound,
    status,
    reporterId,
    deskId,
    flags,
    intakeMillis,
    firstPublicVisibility,
    purgedAt,
    createdAt,
    updatedAt,
  ];
}

class ItemInclude extends _i1.IncludeObject {
  ItemInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Item.t;
}

class ItemIncludeList extends _i1.IncludeList {
  ItemIncludeList._({
    _i1.WhereExpressionBuilder<ItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Item.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Item.t;
}

class ItemRepository {
  const ItemRepository._();

  /// Returns a list of [Item]s matching the given query parameters.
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
  Future<List<Item>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Item>(
      where: where?.call(Item.t),
      orderBy: orderBy?.call(Item.t),
      orderByList: orderByList?.call(Item.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Item] matching the given query parameters.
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
  Future<Item?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemTable>? where,
    int? offset,
    _i1.OrderByBuilder<ItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ItemTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Item>(
      where: where?.call(Item.t),
      orderBy: orderBy?.call(Item.t),
      orderByList: orderByList?.call(Item.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Item] by its [id] or null if no such row exists.
  Future<Item?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Item>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Item]s in the list and returns the inserted rows.
  ///
  /// The returned [Item]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Item>> insert(
    _i1.Session session,
    List<Item> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Item>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Item] and returns the inserted row.
  ///
  /// The returned [Item] will have its `id` field set.
  Future<Item> insertRow(
    _i1.Session session,
    Item row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Item>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Item]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Item>> update(
    _i1.Session session,
    List<Item> rows, {
    _i1.ColumnSelections<ItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Item>(
      rows,
      columns: columns?.call(Item.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Item]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Item> updateRow(
    _i1.Session session,
    Item row, {
    _i1.ColumnSelections<ItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Item>(
      row,
      columns: columns?.call(Item.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Item] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Item?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ItemUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Item>(
      id,
      columnValues: columnValues(Item.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Item]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Item>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ItemUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ItemTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ItemTable>? orderBy,
    _i1.OrderByListBuilder<ItemTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Item>(
      columnValues: columnValues(Item.t.updateTable),
      where: where(Item.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Item.t),
      orderByList: orderByList?.call(Item.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Item]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Item>> delete(
    _i1.Session session,
    List<Item> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Item>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Item].
  Future<Item> deleteRow(
    _i1.Session session,
    Item row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Item>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Item>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ItemTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Item>(
      where: where(Item.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ItemTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Item>(
      where: where?.call(Item.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
