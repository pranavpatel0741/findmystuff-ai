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
import 'loss_field_type.dart' as _i2;

abstract class LossField
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LossField._({
    required this.field,
    required this.value,
    required this.sure,
  });

  factory LossField({
    required _i2.LossFieldType field,
    required String value,
    required bool sure,
  }) = _LossFieldImpl;

  factory LossField.fromJson(Map<String, dynamic> jsonSerialization) {
    return LossField(
      field: _i2.LossFieldType.fromJson((jsonSerialization['field'] as String)),
      value: jsonSerialization['value'] as String,
      sure: jsonSerialization['sure'] as bool,
    );
  }

  _i2.LossFieldType field;

  String value;

  bool sure;

  /// Returns a shallow copy of this [LossField]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LossField copyWith({
    _i2.LossFieldType? field,
    String? value,
    bool? sure,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LossField',
      'field': field.toJson(),
      'value': value,
      'sure': sure,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LossField',
      'field': field.toJson(),
      'value': value,
      'sure': sure,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LossFieldImpl extends LossField {
  _LossFieldImpl({
    required _i2.LossFieldType field,
    required String value,
    required bool sure,
  }) : super._(
         field: field,
         value: value,
         sure: sure,
       );

  /// Returns a shallow copy of this [LossField]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LossField copyWith({
    _i2.LossFieldType? field,
    String? value,
    bool? sure,
  }) {
    return LossField(
      field: field ?? this.field,
      value: value ?? this.value,
      sure: sure ?? this.sure,
    );
  }
}
