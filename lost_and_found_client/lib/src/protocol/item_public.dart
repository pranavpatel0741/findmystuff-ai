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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'package:lost_and_found_client/src/protocol/protocol.dart' as _i2;

abstract class ItemPublic implements _i1.SerializableModel {
  ItemPublic._({
    this.id,
    required this.itemId,
    this.blurredImageKey,
    required this.coarseAttrs,
    required this.intakeDate,
  });

  factory ItemPublic({
    int? id,
    required int itemId,
    String? blurredImageKey,
    required Map<String, String> coarseAttrs,
    required DateTime intakeDate,
  }) = _ItemPublicImpl;

  factory ItemPublic.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemPublic(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      blurredImageKey: jsonSerialization['blurredImageKey'] as String?,
      coarseAttrs: _i2.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['coarseAttrs'],
      ),
      intakeDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['intakeDate'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int itemId;

  String? blurredImageKey;

  Map<String, String> coarseAttrs;

  DateTime intakeDate;

  /// Returns a shallow copy of this [ItemPublic]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemPublic copyWith({
    int? id,
    int? itemId,
    String? blurredImageKey,
    Map<String, String>? coarseAttrs,
    DateTime? intakeDate,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemPublic',
      if (id != null) 'id': id,
      'itemId': itemId,
      if (blurredImageKey != null) 'blurredImageKey': blurredImageKey,
      'coarseAttrs': coarseAttrs.toJson(),
      'intakeDate': intakeDate.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemPublicImpl extends ItemPublic {
  _ItemPublicImpl({
    int? id,
    required int itemId,
    String? blurredImageKey,
    required Map<String, String> coarseAttrs,
    required DateTime intakeDate,
  }) : super._(
         id: id,
         itemId: itemId,
         blurredImageKey: blurredImageKey,
         coarseAttrs: coarseAttrs,
         intakeDate: intakeDate,
       );

  /// Returns a shallow copy of this [ItemPublic]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemPublic copyWith({
    Object? id = _Undefined,
    int? itemId,
    Object? blurredImageKey = _Undefined,
    Map<String, String>? coarseAttrs,
    DateTime? intakeDate,
  }) {
    return ItemPublic(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      blurredImageKey: blurredImageKey is String?
          ? blurredImageKey
          : this.blurredImageKey,
      coarseAttrs:
          coarseAttrs ??
          this.coarseAttrs.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      intakeDate: intakeDate ?? this.intakeDate,
    );
  }
}
