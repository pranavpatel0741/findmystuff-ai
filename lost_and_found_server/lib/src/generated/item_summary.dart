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
import 'item_type.dart' as _i2;
import 'item_status.dart' as _i3;

abstract class ItemSummary
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ItemSummary._({
    required this.id,
    required this.type,
    required this.category,
    required this.status,
    required this.dateLostFound,
    this.imageUrl,
    this.heldAt,
  });

  factory ItemSummary({
    required int id,
    required _i2.ItemType type,
    required String category,
    required _i3.ItemStatus status,
    required DateTime dateLostFound,
    String? imageUrl,
    String? heldAt,
  }) = _ItemSummaryImpl;

  factory ItemSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemSummary(
      id: jsonSerialization['id'] as int,
      type: _i2.ItemType.fromJson((jsonSerialization['type'] as String)),
      category: jsonSerialization['category'] as String,
      status: _i3.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      dateLostFound: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['dateLostFound'],
      ),
      imageUrl: jsonSerialization['imageUrl'] as String?,
      heldAt: jsonSerialization['heldAt'] as String?,
    );
  }

  int id;

  _i2.ItemType type;

  String category;

  _i3.ItemStatus status;

  DateTime dateLostFound;

  String? imageUrl;

  String? heldAt;

  /// Returns a shallow copy of this [ItemSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemSummary copyWith({
    int? id,
    _i2.ItemType? type,
    String? category,
    _i3.ItemStatus? status,
    DateTime? dateLostFound,
    String? imageUrl,
    String? heldAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemSummary',
      'id': id,
      'type': type.toJson(),
      'category': category,
      'status': status.toJson(),
      'dateLostFound': dateLostFound.toJson(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (heldAt != null) 'heldAt': heldAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ItemSummary',
      'id': id,
      'type': type.toJson(),
      'category': category,
      'status': status.toJson(),
      'dateLostFound': dateLostFound.toJson(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (heldAt != null) 'heldAt': heldAt,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemSummaryImpl extends ItemSummary {
  _ItemSummaryImpl({
    required int id,
    required _i2.ItemType type,
    required String category,
    required _i3.ItemStatus status,
    required DateTime dateLostFound,
    String? imageUrl,
    String? heldAt,
  }) : super._(
         id: id,
         type: type,
         category: category,
         status: status,
         dateLostFound: dateLostFound,
         imageUrl: imageUrl,
         heldAt: heldAt,
       );

  /// Returns a shallow copy of this [ItemSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemSummary copyWith({
    int? id,
    _i2.ItemType? type,
    String? category,
    _i3.ItemStatus? status,
    DateTime? dateLostFound,
    Object? imageUrl = _Undefined,
    Object? heldAt = _Undefined,
  }) {
    return ItemSummary(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      status: status ?? this.status,
      dateLostFound: dateLostFound ?? this.dateLostFound,
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
    );
  }
}
