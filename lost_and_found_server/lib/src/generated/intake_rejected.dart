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

abstract class IntakeRejected
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  IntakeRejected._({required this.reason});

  factory IntakeRejected({required String reason}) = _IntakeRejectedImpl;

  factory IntakeRejected.fromJson(Map<String, dynamic> jsonSerialization) {
    return IntakeRejected(reason: jsonSerialization['reason'] as String);
  }

  String reason;

  /// Returns a shallow copy of this [IntakeRejected]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IntakeRejected copyWith({String? reason});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IntakeRejected',
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'IntakeRejected',
      'reason': reason,
    };
  }

  @override
  String toString() {
    return 'IntakeRejected(reason: $reason)';
  }
}

class _IntakeRejectedImpl extends IntakeRejected {
  _IntakeRejectedImpl({required String reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [IntakeRejected]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IntakeRejected copyWith({String? reason}) {
    return IntakeRejected(reason: reason ?? this.reason);
  }
}
