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
import 'loss_report_state.dart' as _i2;

abstract class AgentReportView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AgentReportView._({
    required this.reportId,
    required this.text,
    required this.filedAt,
    required this.state,
    required this.newMatches,
    this.askedInBy,
  });

  factory AgentReportView({
    required int reportId,
    required String text,
    required DateTime filedAt,
    required _i2.LossReportState state,
    required bool newMatches,
    String? askedInBy,
  }) = _AgentReportViewImpl;

  factory AgentReportView.fromJson(Map<String, dynamic> jsonSerialization) {
    return AgentReportView(
      reportId: jsonSerialization['reportId'] as int,
      text: jsonSerialization['text'] as String,
      filedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['filedAt']),
      state: _i2.LossReportState.fromJson(
        (jsonSerialization['state'] as String),
      ),
      newMatches: jsonSerialization['newMatches'] as bool,
      askedInBy: jsonSerialization['askedInBy'] as String?,
    );
  }

  int reportId;

  String text;

  DateTime filedAt;

  _i2.LossReportState state;

  bool newMatches;

  String? askedInBy;

  /// Returns a shallow copy of this [AgentReportView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AgentReportView copyWith({
    int? reportId,
    String? text,
    DateTime? filedAt,
    _i2.LossReportState? state,
    bool? newMatches,
    String? askedInBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AgentReportView',
      'reportId': reportId,
      'text': text,
      'filedAt': filedAt.toJson(),
      'state': state.toJson(),
      'newMatches': newMatches,
      if (askedInBy != null) 'askedInBy': askedInBy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AgentReportView',
      'reportId': reportId,
      'text': text,
      'filedAt': filedAt.toJson(),
      'state': state.toJson(),
      'newMatches': newMatches,
      if (askedInBy != null) 'askedInBy': askedInBy,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AgentReportViewImpl extends AgentReportView {
  _AgentReportViewImpl({
    required int reportId,
    required String text,
    required DateTime filedAt,
    required _i2.LossReportState state,
    required bool newMatches,
    String? askedInBy,
  }) : super._(
         reportId: reportId,
         text: text,
         filedAt: filedAt,
         state: state,
         newMatches: newMatches,
         askedInBy: askedInBy,
       );

  /// Returns a shallow copy of this [AgentReportView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AgentReportView copyWith({
    int? reportId,
    String? text,
    DateTime? filedAt,
    _i2.LossReportState? state,
    bool? newMatches,
    Object? askedInBy = _Undefined,
  }) {
    return AgentReportView(
      reportId: reportId ?? this.reportId,
      text: text ?? this.text,
      filedAt: filedAt ?? this.filedAt,
      state: state ?? this.state,
      newMatches: newMatches ?? this.newMatches,
      askedInBy: askedInBy is String? ? askedInBy : this.askedInBy,
    );
  }
}
