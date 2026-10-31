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

abstract class IntakeJob
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  IntakeJob._({required this.itemId});

  factory IntakeJob({required int itemId}) = _IntakeJobImpl;

  factory IntakeJob.fromJson(Map<String, dynamic> jsonSerialization) {
    return IntakeJob(itemId: jsonSerialization['itemId'] as int);
  }

  int itemId;

  /// Returns a shallow copy of this [IntakeJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IntakeJob copyWith({int? itemId});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IntakeJob',
      'itemId': itemId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _IntakeJobImpl extends IntakeJob {
  _IntakeJobImpl({required int itemId}) : super._(itemId: itemId);

  /// Returns a shallow copy of this [IntakeJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IntakeJob copyWith({int? itemId}) {
    return IntakeJob(itemId: itemId ?? this.itemId);
  }
}
