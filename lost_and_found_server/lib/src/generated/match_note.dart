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
import 'match_outcome.dart' as _i2;

abstract class MatchNote
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  MatchNote._({
    required this.field,
    required this.said,
    required this.sure,
    required this.outcome,
    this.onRecord,
  });

  factory MatchNote({
    required String field,
    required String said,
    required bool sure,
    required _i2.MatchOutcome outcome,
    String? onRecord,
  }) = _MatchNoteImpl;

  factory MatchNote.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchNote(
      field: jsonSerialization['field'] as String,
      said: jsonSerialization['said'] as String,
      sure: jsonSerialization['sure'] as bool,
      outcome: _i2.MatchOutcome.fromJson(
        (jsonSerialization['outcome'] as String),
      ),
      onRecord: jsonSerialization['onRecord'] as String?,
    );
  }

  String field;

  String said;

  bool sure;

  _i2.MatchOutcome outcome;

  String? onRecord;

  /// Returns a shallow copy of this [MatchNote]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  MatchNote copyWith({
    String? field,
    String? said,
    bool? sure,
    _i2.MatchOutcome? outcome,
    String? onRecord,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchNote',
      'field': field,
      'said': said,
      'sure': sure,
      'outcome': outcome.toJson(),
      if (onRecord != null) 'onRecord': onRecord,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MatchNote',
      'field': field,
      'said': said,
      'sure': sure,
      'outcome': outcome.toJson(),
      if (onRecord != null) 'onRecord': onRecord,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchNoteImpl extends MatchNote {
  _MatchNoteImpl({
    required String field,
    required String said,
    required bool sure,
    required _i2.MatchOutcome outcome,
    String? onRecord,
  }) : super._(
         field: field,
         said: said,
         sure: sure,
         outcome: outcome,
         onRecord: onRecord,
       );

  /// Returns a shallow copy of this [MatchNote]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  MatchNote copyWith({
    String? field,
    String? said,
    bool? sure,
    _i2.MatchOutcome? outcome,
    Object? onRecord = _Undefined,
  }) {
    return MatchNote(
      field: field ?? this.field,
      said: said ?? this.said,
      sure: sure ?? this.sure,
      outcome: outcome ?? this.outcome,
      onRecord: onRecord is String? ? onRecord : this.onRecord,
    );
  }
}
