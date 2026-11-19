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

abstract class DeskInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DeskInfo._({
    required this.name,
    this.location,
    this.hours,
  });

  factory DeskInfo({
    required String name,
    String? location,
    String? hours,
  }) = _DeskInfoImpl;

  factory DeskInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeskInfo(
      name: jsonSerialization['name'] as String,
      location: jsonSerialization['location'] as String?,
      hours: jsonSerialization['hours'] as String?,
    );
  }

  String name;

  String? location;

  String? hours;

  /// Returns a shallow copy of this [DeskInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DeskInfo copyWith({
    String? name,
    String? location,
    String? hours,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeskInfo',
      'name': name,
      if (location != null) 'location': location,
      if (hours != null) 'hours': hours,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeskInfo',
      'name': name,
      if (location != null) 'location': location,
      if (hours != null) 'hours': hours,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeskInfoImpl extends DeskInfo {
  _DeskInfoImpl({
    required String name,
    String? location,
    String? hours,
  }) : super._(
         name: name,
         location: location,
         hours: hours,
       );

  /// Returns a shallow copy of this [DeskInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DeskInfo copyWith({
    String? name,
    Object? location = _Undefined,
    Object? hours = _Undefined,
  }) {
    return DeskInfo(
      name: name ?? this.name,
      location: location is String? ? location : this.location,
      hours: hours is String? ? hours : this.hours,
    );
  }
}
