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

abstract class ClaimPhotos
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ClaimPhotos._({
    this.claimant,
    this.report,
  });

  factory ClaimPhotos({
    String? claimant,
    String? report,
  }) = _ClaimPhotosImpl;

  factory ClaimPhotos.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClaimPhotos(
      claimant: jsonSerialization['claimant'] as String?,
      report: jsonSerialization['report'] as String?,
    );
  }

  String? claimant;

  String? report;

  /// Returns a shallow copy of this [ClaimPhotos]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ClaimPhotos copyWith({
    String? claimant,
    String? report,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClaimPhotos',
      if (claimant != null) 'claimant': claimant,
      if (report != null) 'report': report,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClaimPhotos',
      if (claimant != null) 'claimant': claimant,
      if (report != null) 'report': report,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClaimPhotosImpl extends ClaimPhotos {
  _ClaimPhotosImpl({
    String? claimant,
    String? report,
  }) : super._(
         claimant: claimant,
         report: report,
       );

  /// Returns a shallow copy of this [ClaimPhotos]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ClaimPhotos copyWith({
    Object? claimant = _Undefined,
    Object? report = _Undefined,
  }) {
    return ClaimPhotos(
      claimant: claimant is String? ? claimant : this.claimant,
      report: report is String? ? report : this.report,
    );
  }
}
