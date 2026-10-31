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

abstract class LossReportRejected
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  LossReportRejected._({required this.reason});

  factory LossReportRejected({required String reason}) =
      _LossReportRejectedImpl;

  factory LossReportRejected.fromJson(Map<String, dynamic> jsonSerialization) {
    return LossReportRejected(reason: jsonSerialization['reason'] as String);
  }

  String reason;

  /// Returns a shallow copy of this [LossReportRejected]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LossReportRejected copyWith({String? reason});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LossReportRejected',
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LossReportRejected',
      'reason': reason,
    };
  }

  @override
  String toString() {
    return 'LossReportRejected(reason: $reason)';
  }
}

class _LossReportRejectedImpl extends LossReportRejected {
  _LossReportRejectedImpl({required String reason}) : super._(reason: reason);

  /// Returns a shallow copy of this [LossReportRejected]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LossReportRejected copyWith({String? reason}) {
    return LossReportRejected(reason: reason ?? this.reason);
  }
}
