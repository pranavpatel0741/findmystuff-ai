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

abstract class PhotoCheckJob
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PhotoCheckJob._({
    required this.claimId,
    required this.attempt,
  });

  factory PhotoCheckJob({
    required int claimId,
    required int attempt,
  }) = _PhotoCheckJobImpl;

  factory PhotoCheckJob.fromJson(Map<String, dynamic> jsonSerialization) {
    return PhotoCheckJob(
      claimId: jsonSerialization['claimId'] as int,
      attempt: jsonSerialization['attempt'] as int,
    );
  }

  int claimId;

  int attempt;

  /// Returns a shallow copy of this [PhotoCheckJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PhotoCheckJob copyWith({
    int? claimId,
    int? attempt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PhotoCheckJob',
      'claimId': claimId,
      'attempt': attempt,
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

class _PhotoCheckJobImpl extends PhotoCheckJob {
  _PhotoCheckJobImpl({
    required int claimId,
    required int attempt,
  }) : super._(
         claimId: claimId,
         attempt: attempt,
       );

  /// Returns a shallow copy of this [PhotoCheckJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PhotoCheckJob copyWith({
    int? claimId,
    int? attempt,
  }) {
    return PhotoCheckJob(
      claimId: claimId ?? this.claimId,
      attempt: attempt ?? this.attempt,
    );
  }
}
