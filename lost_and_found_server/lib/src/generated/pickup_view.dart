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

abstract class PickupView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PickupView._({
    required this.claimId,
    required this.itemId,
    required this.category,
    this.claimant,
    this.heldAt,
    this.collectBy,
    this.collectedAt,
  });

  factory PickupView({
    required int claimId,
    required int itemId,
    required String category,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) = _PickupViewImpl;

  factory PickupView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PickupView(
      claimId: jsonSerialization['claimId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      claimant: jsonSerialization['claimant'] as String?,
      heldAt: jsonSerialization['heldAt'] as String?,
      collectBy: jsonSerialization['collectBy'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['collectBy']),
      collectedAt: jsonSerialization['collectedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['collectedAt'],
            ),
    );
  }

  int claimId;

  int itemId;

  String category;

  String? claimant;

  String? heldAt;

  DateTime? collectBy;

  DateTime? collectedAt;

  /// Returns a shallow copy of this [PickupView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PickupView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PickupView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      if (claimant != null) 'claimant': claimant,
      if (heldAt != null) 'heldAt': heldAt,
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PickupView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      if (claimant != null) 'claimant': claimant,
      if (heldAt != null) 'heldAt': heldAt,
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PickupViewImpl extends PickupView {
  _PickupViewImpl({
    required int claimId,
    required int itemId,
    required String category,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         claimant: claimant,
         heldAt: heldAt,
         collectBy: collectBy,
         collectedAt: collectedAt,
       );

  /// Returns a shallow copy of this [PickupView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PickupView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    Object? claimant = _Undefined,
    Object? heldAt = _Undefined,
    Object? collectBy = _Undefined,
    Object? collectedAt = _Undefined,
  }) {
    return PickupView(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      claimant: claimant is String? ? claimant : this.claimant,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      collectBy: collectBy is DateTime? ? collectBy : this.collectBy,
      collectedAt: collectedAt is DateTime? ? collectedAt : this.collectedAt,
    );
  }
}
