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

abstract class SeenDetail
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SeenDetail._({
    this.kind,
    required this.detail,
    this.photo,
    this.visibility,
    this.checked,
  });

  factory SeenDetail({
    String? kind,
    required String detail,
    int? photo,
    String? visibility,
    String? checked,
  }) = _SeenDetailImpl;

  factory SeenDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return SeenDetail(
      kind: jsonSerialization['kind'] as String?,
      detail: jsonSerialization['detail'] as String,
      photo: jsonSerialization['photo'] as int?,
      visibility: jsonSerialization['visibility'] as String?,
      checked: jsonSerialization['checked'] as String?,
    );
  }

  String? kind;

  String detail;

  int? photo;

  String? visibility;

  String? checked;

  /// Returns a shallow copy of this [SeenDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SeenDetail copyWith({
    String? kind,
    String? detail,
    int? photo,
    String? visibility,
    String? checked,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SeenDetail',
      if (kind != null) 'kind': kind,
      'detail': detail,
      if (photo != null) 'photo': photo,
      if (visibility != null) 'visibility': visibility,
      if (checked != null) 'checked': checked,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SeenDetail',
      if (kind != null) 'kind': kind,
      'detail': detail,
      if (photo != null) 'photo': photo,
      if (visibility != null) 'visibility': visibility,
      if (checked != null) 'checked': checked,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SeenDetailImpl extends SeenDetail {
  _SeenDetailImpl({
    String? kind,
    required String detail,
    int? photo,
    String? visibility,
    String? checked,
  }) : super._(
         kind: kind,
         detail: detail,
         photo: photo,
         visibility: visibility,
         checked: checked,
       );

  /// Returns a shallow copy of this [SeenDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SeenDetail copyWith({
    Object? kind = _Undefined,
    String? detail,
    Object? photo = _Undefined,
    Object? visibility = _Undefined,
    Object? checked = _Undefined,
  }) {
    return SeenDetail(
      kind: kind is String? ? kind : this.kind,
      detail: detail ?? this.detail,
      photo: photo is int? ? photo : this.photo,
      visibility: visibility is String? ? visibility : this.visibility,
      checked: checked is String? ? checked : this.checked,
    );
  }
}
