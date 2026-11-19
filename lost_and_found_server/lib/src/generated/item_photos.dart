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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i2;

abstract class ItemPhotos
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ItemPhotos._({
    required this.photos,
    this.contents,
  });

  factory ItemPhotos({
    required List<String> photos,
    String? contents,
  }) = _ItemPhotosImpl;

  factory ItemPhotos.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemPhotos(
      photos: _i2.Protocol().deserialize<List<String>>(
        jsonSerialization['photos'],
      ),
      contents: jsonSerialization['contents'] as String?,
    );
  }

  List<String> photos;

  String? contents;

  /// Returns a shallow copy of this [ItemPhotos]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemPhotos copyWith({
    List<String>? photos,
    String? contents,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemPhotos',
      'photos': photos.toJson(),
      if (contents != null) 'contents': contents,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ItemPhotos',
      'photos': photos.toJson(),
      if (contents != null) 'contents': contents,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemPhotosImpl extends ItemPhotos {
  _ItemPhotosImpl({
    required List<String> photos,
    String? contents,
  }) : super._(
         photos: photos,
         contents: contents,
       );

  /// Returns a shallow copy of this [ItemPhotos]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemPhotos copyWith({
    List<String>? photos,
    Object? contents = _Undefined,
  }) {
    return ItemPhotos(
      photos: photos ?? this.photos.map((e0) => e0).toList(),
      contents: contents is String? ? contents : this.contents,
    );
  }
}
