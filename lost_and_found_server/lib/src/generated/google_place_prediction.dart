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

abstract class GooglePlacePrediction
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GooglePlacePrediction._({
    required this.description,
    required this.placeId,
  });

  factory GooglePlacePrediction({
    required String description,
    required String placeId,
  }) = _GooglePlacePredictionImpl;

  factory GooglePlacePrediction.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return GooglePlacePrediction(
      description: jsonSerialization['description'] as String,
      placeId: jsonSerialization['placeId'] as String,
    );
  }

  String description;

  String placeId;

  /// Returns a shallow copy of this [GooglePlacePrediction]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GooglePlacePrediction copyWith({
    String? description,
    String? placeId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GooglePlacePrediction',
      'description': description,
      'placeId': placeId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GooglePlacePrediction',
      'description': description,
      'placeId': placeId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GooglePlacePredictionImpl extends GooglePlacePrediction {
  _GooglePlacePredictionImpl({
    required String description,
    required String placeId,
  }) : super._(
         description: description,
         placeId: placeId,
       );

  /// Returns a shallow copy of this [GooglePlacePrediction]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GooglePlacePrediction copyWith({
    String? description,
    String? placeId,
  }) {
    return GooglePlacePrediction(
      description: description ?? this.description,
      placeId: placeId ?? this.placeId,
    );
  }
}
