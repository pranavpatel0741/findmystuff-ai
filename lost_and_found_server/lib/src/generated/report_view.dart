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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class ReportView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ReportView._({
    required this.reportId,
    required this.seeker,
    required this.text,
    required this.fields,
    this.lostAt,
    required this.filedAt,
    required this.alerted,
    required this.shown,
    required this.hasPhoto,
  });

  factory ReportView({
    required int reportId,
    required String seeker,
    required String text,
    required List<_i2.LossField> fields,
    DateTime? lostAt,
    required DateTime filedAt,
    required bool alerted,
    required int shown,
    required bool hasPhoto,
  }) = _ReportViewImpl;

  factory ReportView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReportView(
      reportId: jsonSerialization['reportId'] as int,
      seeker: jsonSerialization['seeker'] as String,
      text: jsonSerialization['text'] as String,
      fields: _i3.Protocol().deserialize<List<_i2.LossField>>(
        jsonSerialization['fields'],
      ),
      lostAt: jsonSerialization['lostAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lostAt']),
      filedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['filedAt']),
      alerted: jsonSerialization['alerted'] as bool,
      shown: jsonSerialization['shown'] as int,
      hasPhoto: jsonSerialization['hasPhoto'] as bool,
    );
  }

  int reportId;

  String seeker;

  String text;

  List<_i2.LossField> fields;

  DateTime? lostAt;

  DateTime filedAt;

  bool alerted;

  int shown;

  bool hasPhoto;

  /// Returns a shallow copy of this [ReportView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReportView copyWith({
    int? reportId,
    String? seeker,
    String? text,
    List<_i2.LossField>? fields,
    DateTime? lostAt,
    DateTime? filedAt,
    bool? alerted,
    int? shown,
    bool? hasPhoto,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReportView',
      'reportId': reportId,
      'seeker': seeker,
      'text': text,
      'fields': fields.toJson(valueToJson: (v) => v.toJson()),
      if (lostAt != null) 'lostAt': lostAt?.toJson(),
      'filedAt': filedAt.toJson(),
      'alerted': alerted,
      'shown': shown,
      'hasPhoto': hasPhoto,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReportView',
      'reportId': reportId,
      'seeker': seeker,
      'text': text,
      'fields': fields.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (lostAt != null) 'lostAt': lostAt?.toJson(),
      'filedAt': filedAt.toJson(),
      'alerted': alerted,
      'shown': shown,
      'hasPhoto': hasPhoto,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReportViewImpl extends ReportView {
  _ReportViewImpl({
    required int reportId,
    required String seeker,
    required String text,
    required List<_i2.LossField> fields,
    DateTime? lostAt,
    required DateTime filedAt,
    required bool alerted,
    required int shown,
    required bool hasPhoto,
  }) : super._(
         reportId: reportId,
         seeker: seeker,
         text: text,
         fields: fields,
         lostAt: lostAt,
         filedAt: filedAt,
         alerted: alerted,
         shown: shown,
         hasPhoto: hasPhoto,
       );

  /// Returns a shallow copy of this [ReportView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReportView copyWith({
    int? reportId,
    String? seeker,
    String? text,
    List<_i2.LossField>? fields,
    Object? lostAt = _Undefined,
    DateTime? filedAt,
    bool? alerted,
    int? shown,
    bool? hasPhoto,
  }) {
    return ReportView(
      reportId: reportId ?? this.reportId,
      seeker: seeker ?? this.seeker,
      text: text ?? this.text,
      fields: fields ?? this.fields.map((e0) => e0.copyWith()).toList(),
      lostAt: lostAt is DateTime? ? lostAt : this.lostAt,
      filedAt: filedAt ?? this.filedAt,
      alerted: alerted ?? this.alerted,
      shown: shown ?? this.shown,
      hasPhoto: hasPhoto ?? this.hasPhoto,
    );
  }
}
