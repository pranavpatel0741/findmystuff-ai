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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'loss_field.dart' as _i2;
import 'loss_report_state.dart' as _i3;
import 'package:lost_and_found_client/src/protocol/protocol.dart' as _i4;

abstract class LossReport implements _i1.SerializableModel {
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
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _i1.UuidValue userId;

  String text;

  List<_i2.LossField> fields;

  DateTime? lostAt;

  DateTime filedAt;

  _i3.LossReportState state;

  DateTime? alertedAt;

  DateTime? closedAt;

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
    };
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
    );
  }
}
