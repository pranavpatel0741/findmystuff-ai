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

abstract class PersonView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PersonView._({
    required this.email,
    this.name,
    required this.staff,
    this.desk,
  });

  factory PersonView({
    required String email,
    String? name,
    required bool staff,
    String? desk,
  }) = _PersonViewImpl;

  factory PersonView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PersonView(
      email: jsonSerialization['email'] as String,
      name: jsonSerialization['name'] as String?,
      staff: jsonSerialization['staff'] as bool,
      desk: jsonSerialization['desk'] as String?,
    );
  }

  String email;

  String? name;

  bool staff;

  String? desk;

  /// Returns a shallow copy of this [PersonView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PersonView copyWith({
    String? email,
    String? name,
    bool? staff,
    String? desk,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PersonView',
      'email': email,
      if (name != null) 'name': name,
      'staff': staff,
      if (desk != null) 'desk': desk,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PersonView',
      'email': email,
      if (name != null) 'name': name,
      'staff': staff,
      if (desk != null) 'desk': desk,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PersonViewImpl extends PersonView {
  _PersonViewImpl({
    required String email,
    String? name,
    required bool staff,
    String? desk,
  }) : super._(
         email: email,
         name: name,
         staff: staff,
         desk: desk,
       );

  /// Returns a shallow copy of this [PersonView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PersonView copyWith({
    String? email,
    Object? name = _Undefined,
    bool? staff,
    Object? desk = _Undefined,
  }) {
    return PersonView(
      email: email ?? this.email,
      name: name is String? ? name : this.name,
      staff: staff ?? this.staff,
      desk: desk is String? ? desk : this.desk,
    );
  }
}
