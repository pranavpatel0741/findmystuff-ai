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
  IntakeJob._({
    required this.itemId,
    required this.category,
    required this.location,
    required this.attempt,
  });

  factory IntakeJob({
    required int itemId,
    required String category,
    required String location,
    required int attempt,
  }) = _IntakeJobImpl;

  factory IntakeJob.fromJson(Map<String, dynamic> jsonSerialization) {
    return IntakeJob(
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      attempt: jsonSerialization['attempt'] as int,
    );
  }

  int itemId;

  String category;

  String location;

  int attempt;

  /// Returns a shallow copy of this [IntakeJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  IntakeJob copyWith({
    int? itemId,
    String? category,
    String? location,
    int? attempt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'IntakeJob',
      'itemId': itemId,
      'category': category,
      'location': location,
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

class _IntakeJobImpl extends IntakeJob {
  _IntakeJobImpl({
    required int itemId,
    required String category,
    required String location,
    required int attempt,
  }) : super._(
         itemId: itemId,
         category: category,
         location: location,
         attempt: attempt,
       );

  /// Returns a shallow copy of this [IntakeJob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  IntakeJob copyWith({
    int? itemId,
    String? category,
    String? location,
    int? attempt,
  }) {
    return IntakeJob(
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      location: location ?? this.location,
      attempt: attempt ?? this.attempt,
    );
  }
}
