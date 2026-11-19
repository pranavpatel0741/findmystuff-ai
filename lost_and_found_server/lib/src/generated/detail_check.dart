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
import 'detail_verdict.dart' as _i2;

abstract class DetailCheck
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DetailCheck._({
    required this.source,
    required this.index,
    required this.detail,
    required this.verdict,
    required this.zoomed,
    this.staff,
    this.decidedBy,
    this.decidedAt,
  });

  factory DetailCheck({
    required String source,
    required int index,
    required String detail,
    required _i2.DetailVerdict verdict,
    required bool zoomed,
    String? staff,
    String? decidedBy,
    DateTime? decidedAt,
  }) = _DetailCheckImpl;

  factory DetailCheck.fromJson(Map<String, dynamic> jsonSerialization) {
    return DetailCheck(
      source: jsonSerialization['source'] as String,
      index: jsonSerialization['index'] as int,
      detail: jsonSerialization['detail'] as String,
      verdict: _i2.DetailVerdict.fromJson(
        (jsonSerialization['verdict'] as String),
      ),
      zoomed: jsonSerialization['zoomed'] as bool,
      staff: jsonSerialization['staff'] as String?,
      decidedBy: jsonSerialization['decidedBy'] as String?,
      decidedAt: jsonSerialization['decidedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['decidedAt']),
    );
  }

  String source;

  int index;

  String detail;

  _i2.DetailVerdict verdict;

  bool zoomed;

  String? staff;

  String? decidedBy;

  DateTime? decidedAt;

  /// Returns a shallow copy of this [DetailCheck]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DetailCheck copyWith({
    String? source,
    int? index,
    String? detail,
    _i2.DetailVerdict? verdict,
    bool? zoomed,
    String? staff,
    String? decidedBy,
    DateTime? decidedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DetailCheck',
      'source': source,
      'index': index,
      'detail': detail,
      'verdict': verdict.toJson(),
      'zoomed': zoomed,
      if (staff != null) 'staff': staff,
      if (decidedBy != null) 'decidedBy': decidedBy,
      if (decidedAt != null) 'decidedAt': decidedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DetailCheck',
      'source': source,
      'index': index,
      'detail': detail,
      'verdict': verdict.toJson(),
      'zoomed': zoomed,
      if (staff != null) 'staff': staff,
      if (decidedBy != null) 'decidedBy': decidedBy,
      if (decidedAt != null) 'decidedAt': decidedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DetailCheckImpl extends DetailCheck {
  _DetailCheckImpl({
    required String source,
    required int index,
    required String detail,
    required _i2.DetailVerdict verdict,
    required bool zoomed,
    String? staff,
    String? decidedBy,
    DateTime? decidedAt,
  }) : super._(
         source: source,
         index: index,
         detail: detail,
         verdict: verdict,
         zoomed: zoomed,
         staff: staff,
         decidedBy: decidedBy,
         decidedAt: decidedAt,
       );

  /// Returns a shallow copy of this [DetailCheck]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DetailCheck copyWith({
    String? source,
    int? index,
    String? detail,
    _i2.DetailVerdict? verdict,
    bool? zoomed,
    Object? staff = _Undefined,
    Object? decidedBy = _Undefined,
    Object? decidedAt = _Undefined,
  }) {
    return DetailCheck(
      source: source ?? this.source,
      index: index ?? this.index,
      detail: detail ?? this.detail,
      verdict: verdict ?? this.verdict,
      zoomed: zoomed ?? this.zoomed,
      staff: staff is String? ? staff : this.staff,
      decidedBy: decidedBy is String? ? decidedBy : this.decidedBy,
      decidedAt: decidedAt is DateTime? ? decidedAt : this.decidedAt,
    );
  }
}
