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
import 'grade_result.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class Challenge
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  Challenge._({
    this.id,
    required this.claimId,
    required this.featureKeys,
    required this.questions,
    this.sealedDetails,
    this.detailSources,
    this.selection,
    required this.required,
    required this.unverifiable,
    this.answers,
    this.results,
    this.gradeModel,
    this.gradePrompt,
    this.gradeSkills,
    this.answeredAt,
  });

  factory Challenge({
    int? id,
    required int claimId,
    required List<String> featureKeys,
    required List<String> questions,
    List<String>? sealedDetails,
    List<String>? detailSources,
    String? selection,
    required int required,
    required bool unverifiable,
    List<String>? answers,
    List<_i2.GradeResult>? results,
    String? gradeModel,
    String? gradePrompt,
    List<String>? gradeSkills,
    DateTime? answeredAt,
  }) = _ChallengeImpl;

  factory Challenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return Challenge(
      id: jsonSerialization['id'] as int?,
      claimId: jsonSerialization['claimId'] as int,
      featureKeys: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['featureKeys'],
      ),
      questions: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['questions'],
      ),
      sealedDetails: jsonSerialization['sealedDetails'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['sealedDetails'],
            ),
      detailSources: jsonSerialization['detailSources'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['detailSources'],
            ),
      selection: jsonSerialization['selection'] as String?,
      required: jsonSerialization['required'] as int,
      unverifiable: jsonSerialization['unverifiable'] as bool,
      answers: jsonSerialization['answers'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['answers'],
            ),
      results: jsonSerialization['results'] == null
          ? null
          : _i3.Protocol().deserialize<List<_i2.GradeResult>>(
              jsonSerialization['results'],
            ),
      gradeModel: jsonSerialization['gradeModel'] as String?,
      gradePrompt: jsonSerialization['gradePrompt'] as String?,
      gradeSkills: jsonSerialization['gradeSkills'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['gradeSkills'],
            ),
      answeredAt: jsonSerialization['answeredAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['answeredAt']),
    );
  }

  static final t = ChallengeTable();

  static const db = ChallengeRepository._();

  @override
  int? id;

  int claimId;

  List<String> featureKeys;

  List<String> questions;

  List<String>? sealedDetails;

  List<String>? detailSources;

  String? selection;

  int required;

  bool unverifiable;

  List<String>? answers;

  List<_i2.GradeResult>? results;

  String? gradeModel;

  String? gradePrompt;

  List<String>? gradeSkills;

  DateTime? answeredAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [Challenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Challenge copyWith({
    int? id,
    int? claimId,
    List<String>? featureKeys,
    List<String>? questions,
    List<String>? sealedDetails,
    List<String>? detailSources,
    String? selection,
    int? required,
    bool? unverifiable,
    List<String>? answers,
    List<_i2.GradeResult>? results,
    String? gradeModel,
    String? gradePrompt,
    List<String>? gradeSkills,
    DateTime? answeredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Challenge',
      if (id != null) 'id': id,
      'claimId': claimId,
      'featureKeys': featureKeys.toJson(),
      'questions': questions.toJson(),
      if (sealedDetails != null) 'sealedDetails': sealedDetails?.toJson(),
      if (detailSources != null) 'detailSources': detailSources?.toJson(),
      if (selection != null) 'selection': selection,
      'required': required,
      'unverifiable': unverifiable,
      if (answers != null) 'answers': answers?.toJson(),
      if (results != null)
        'results': results?.toJson(valueToJson: (v) => v.toJson()),
      if (gradeModel != null) 'gradeModel': gradeModel,
      if (gradePrompt != null) 'gradePrompt': gradePrompt,
      if (gradeSkills != null) 'gradeSkills': gradeSkills?.toJson(),
      if (answeredAt != null) 'answeredAt': answeredAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ChallengeInclude include() {
    return ChallengeInclude._();
  }

  static ChallengeIncludeList includeList({
    _i1.WhereExpressionBuilder<ChallengeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ChallengeTable>? orderByList,
    ChallengeInclude? include,
  }) {
    return ChallengeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Challenge.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Challenge.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ChallengeImpl extends Challenge {
  _ChallengeImpl({
    int? id,
    required int claimId,
    required List<String> featureKeys,
    required List<String> questions,
    List<String>? sealedDetails,
    List<String>? detailSources,
    String? selection,
    required int required,
    required bool unverifiable,
    List<String>? answers,
    List<_i2.GradeResult>? results,
    String? gradeModel,
    String? gradePrompt,
    List<String>? gradeSkills,
    DateTime? answeredAt,
  }) : super._(
         id: id,
         claimId: claimId,
         featureKeys: featureKeys,
         questions: questions,
         sealedDetails: sealedDetails,
         detailSources: detailSources,
         selection: selection,
         required: required,
         unverifiable: unverifiable,
         answers: answers,
         results: results,
         gradeModel: gradeModel,
         gradePrompt: gradePrompt,
         gradeSkills: gradeSkills,
         answeredAt: answeredAt,
       );

  /// Returns a shallow copy of this [Challenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Challenge copyWith({
    Object? id = _Undefined,
    int? claimId,
    List<String>? featureKeys,
    List<String>? questions,
    Object? sealedDetails = _Undefined,
    Object? detailSources = _Undefined,
    Object? selection = _Undefined,
    int? required,
    bool? unverifiable,
    Object? answers = _Undefined,
    Object? results = _Undefined,
    Object? gradeModel = _Undefined,
    Object? gradePrompt = _Undefined,
    Object? gradeSkills = _Undefined,
    Object? answeredAt = _Undefined,
  }) {
    return Challenge(
      id: id is int? ? id : this.id,
      claimId: claimId ?? this.claimId,
      featureKeys: featureKeys ?? this.featureKeys.map((e0) => e0).toList(),
      questions: questions ?? this.questions.map((e0) => e0).toList(),
      sealedDetails: sealedDetails is List<String>?
          ? sealedDetails
          : this.sealedDetails?.map((e0) => e0).toList(),
      detailSources: detailSources is List<String>?
          ? detailSources
          : this.detailSources?.map((e0) => e0).toList(),
      selection: selection is String? ? selection : this.selection,
      required: required ?? this.required,
      unverifiable: unverifiable ?? this.unverifiable,
      answers: answers is List<String>?
          ? answers
          : this.answers?.map((e0) => e0).toList(),
      results: results is List<_i2.GradeResult>?
          ? results
          : this.results?.map((e0) => e0).toList(),
      gradeModel: gradeModel is String? ? gradeModel : this.gradeModel,
      gradePrompt: gradePrompt is String? ? gradePrompt : this.gradePrompt,
      gradeSkills: gradeSkills is List<String>?
          ? gradeSkills
          : this.gradeSkills?.map((e0) => e0).toList(),
      answeredAt: answeredAt is DateTime? ? answeredAt : this.answeredAt,
    );
  }
}

class ChallengeUpdateTable extends _i1.UpdateTable<ChallengeTable> {
  ChallengeUpdateTable(super.table);

  _i1.ColumnValue<int, int> claimId(int value) => _i1.ColumnValue(
    table.claimId,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> featureKeys(List<String> value) =>
      _i1.ColumnValue(
        table.featureKeys,
        value,
      );

  _i1.ColumnValue<List<String>, List<String>> questions(List<String> value) =>
      _i1.ColumnValue(
        table.questions,
        value,
      );

  _i1.ColumnValue<List<String>, List<String>> sealedDetails(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.sealedDetails,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> detailSources(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.detailSources,
    value,
  );

  _i1.ColumnValue<String, String> selection(String? value) => _i1.ColumnValue(
    table.selection,
    value,
  );

  _i1.ColumnValue<int, int> required(int value) => _i1.ColumnValue(
    table.required,
    value,
  );

  _i1.ColumnValue<bool, bool> unverifiable(bool value) => _i1.ColumnValue(
    table.unverifiable,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> answers(List<String>? value) =>
      _i1.ColumnValue(
        table.answers,
        value,
      );

  _i1.ColumnValue<List<_i2.GradeResult>, List<_i2.GradeResult>> results(
    List<_i2.GradeResult>? value,
  ) => _i1.ColumnValue(
    table.results,
    value,
  );

  _i1.ColumnValue<String, String> gradeModel(String? value) => _i1.ColumnValue(
    table.gradeModel,
    value,
  );

  _i1.ColumnValue<String, String> gradePrompt(String? value) => _i1.ColumnValue(
    table.gradePrompt,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> gradeSkills(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.gradeSkills,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> answeredAt(DateTime? value) =>
      _i1.ColumnValue(
        table.answeredAt,
        value,
      );
}

class ChallengeTable extends _i1.Table<int?> {
  ChallengeTable({super.tableRelation}) : super(tableName: 'challenge') {
    updateTable = ChallengeUpdateTable(this);
    claimId = _i1.ColumnInt(
      'claimId',
      this,
    );
    featureKeys = _i1.ColumnSerializable<List<String>>(
      'featureKeys',
      this,
    );
    questions = _i1.ColumnSerializable<List<String>>(
      'questions',
      this,
    );
    sealedDetails = _i1.ColumnSerializable<List<String>>(
      'sealedDetails',
      this,
    );
    detailSources = _i1.ColumnSerializable<List<String>>(
      'detailSources',
      this,
    );
    selection = _i1.ColumnString(
      'selection',
      this,
    );
    required = _i1.ColumnInt(
      'required',
      this,
    );
    unverifiable = _i1.ColumnBool(
      'unverifiable',
      this,
    );
    answers = _i1.ColumnSerializable<List<String>>(
      'answers',
      this,
    );
    results = _i1.ColumnSerializable<List<_i2.GradeResult>>(
      'results',
      this,
    );
    gradeModel = _i1.ColumnString(
      'gradeModel',
      this,
    );
    gradePrompt = _i1.ColumnString(
      'gradePrompt',
      this,
    );
    gradeSkills = _i1.ColumnSerializable<List<String>>(
      'gradeSkills',
      this,
    );
    answeredAt = _i1.ColumnDateTime(
      'answeredAt',
      this,
    );
  }

  late final ChallengeUpdateTable updateTable;

  late final _i1.ColumnInt claimId;

  late final _i1.ColumnSerializable<List<String>> featureKeys;

  late final _i1.ColumnSerializable<List<String>> questions;

  late final _i1.ColumnSerializable<List<String>> sealedDetails;

  late final _i1.ColumnSerializable<List<String>> detailSources;

  late final _i1.ColumnString selection;

  late final _i1.ColumnInt required;

  late final _i1.ColumnBool unverifiable;

  late final _i1.ColumnSerializable<List<String>> answers;

  late final _i1.ColumnSerializable<List<_i2.GradeResult>> results;

  late final _i1.ColumnString gradeModel;

  late final _i1.ColumnString gradePrompt;

  late final _i1.ColumnSerializable<List<String>> gradeSkills;

  late final _i1.ColumnDateTime answeredAt;

  @override
  List<_i1.Column> get columns => [
    id,
    claimId,
    featureKeys,
    questions,
    sealedDetails,
    detailSources,
    selection,
    required,
    unverifiable,
    answers,
    results,
    gradeModel,
    gradePrompt,
    gradeSkills,
    answeredAt,
  ];
}

class ChallengeInclude extends _i1.IncludeObject {
  ChallengeInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => Challenge.t;
}

class ChallengeIncludeList extends _i1.IncludeList {
  ChallengeIncludeList._({
    _i1.WhereExpressionBuilder<ChallengeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Challenge.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Challenge.t;
}

class ChallengeRepository {
  const ChallengeRepository._();

  /// Returns a list of [Challenge]s matching the given query parameters.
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
  Future<List<Challenge>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ChallengeTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ChallengeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.find<Challenge>(
      where: where?.call(Challenge.t),
      orderBy: orderBy?.call(Challenge.t),
      orderByList: orderByList?.call(Challenge.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Returns the first matching [Challenge] matching the given query parameters.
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
  Future<Challenge?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ChallengeTable>? where,
    int? offset,
    _i1.OrderByBuilder<ChallengeTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ChallengeTable>? orderByList,
    _i1.Transaction? transaction,
  }) async {
    return session.db.findFirstRow<Challenge>(
      where: where?.call(Challenge.t),
      orderBy: orderBy?.call(Challenge.t),
      orderByList: orderByList?.call(Challenge.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
    );
  }

  /// Finds a single [Challenge] by its [id] or null if no such row exists.
  Future<Challenge?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.findById<Challenge>(
      id,
      transaction: transaction,
    );
  }

  /// Inserts all [Challenge]s in the list and returns the inserted rows.
  ///
  /// The returned [Challenge]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Challenge>> insert(
    _i1.Session session,
    List<Challenge> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Challenge>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Challenge] and returns the inserted row.
  ///
  /// The returned [Challenge] will have its `id` field set.
  Future<Challenge> insertRow(
    _i1.Session session,
    Challenge row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Challenge>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Challenge]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Challenge>> update(
    _i1.Session session,
    List<Challenge> rows, {
    _i1.ColumnSelections<ChallengeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Challenge>(
      rows,
      columns: columns?.call(Challenge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Challenge]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Challenge> updateRow(
    _i1.Session session,
    Challenge row, {
    _i1.ColumnSelections<ChallengeTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Challenge>(
      row,
      columns: columns?.call(Challenge.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Challenge] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Challenge?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ChallengeUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Challenge>(
      id,
      columnValues: columnValues(Challenge.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Challenge]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Challenge>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ChallengeUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ChallengeTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ChallengeTable>? orderBy,
    _i1.OrderByListBuilder<ChallengeTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Challenge>(
      columnValues: columnValues(Challenge.t.updateTable),
      where: where(Challenge.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Challenge.t),
      orderByList: orderByList?.call(Challenge.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Challenge]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Challenge>> delete(
    _i1.Session session,
    List<Challenge> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Challenge>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Challenge].
  Future<Challenge> deleteRow(
    _i1.Session session,
    Challenge row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Challenge>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Challenge>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ChallengeTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Challenge>(
      where: where(Challenge.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ChallengeTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Challenge>(
      where: where?.call(Challenge.t),
      limit: limit,
      transaction: transaction,
    );
  }
}
