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
import 'claim_status.dart' as _i2;

abstract class ClaimView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ClaimView._({
    required this.claimId,
    required this.itemId,
    required this.category,
    required this.status,
    required this.message,
    this.heldAt,
    this.pickupCode,
    this.collectBy,
    this.collectedAt,
  });

  factory ClaimView({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required String message,
    String? heldAt,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) = _ClaimViewImpl;

  factory ClaimView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClaimView(
      claimId: jsonSerialization['claimId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      message: jsonSerialization['message'] as String,
      heldAt: jsonSerialization['heldAt'] as String?,
      pickupCode: jsonSerialization['pickupCode'] as String?,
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

  _i2.ClaimStatus status;

  String message;

  String? heldAt;

  String? pickupCode;

  DateTime? collectBy;

  DateTime? collectedAt;

  /// Returns a shallow copy of this [ClaimView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ClaimView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    String? message,
    String? heldAt,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClaimView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'message': message,
      if (heldAt != null) 'heldAt': heldAt,
      if (pickupCode != null) 'pickupCode': pickupCode,
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClaimView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'message': message,
      if (heldAt != null) 'heldAt': heldAt,
      if (pickupCode != null) 'pickupCode': pickupCode,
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

class _ClaimViewImpl extends ClaimView {
  _ClaimViewImpl({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required String message,
    String? heldAt,
    String? pickupCode,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         message: message,
         heldAt: heldAt,
         pickupCode: pickupCode,
         collectBy: collectBy,
         collectedAt: collectedAt,
       );

  /// Returns a shallow copy of this [ClaimView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ClaimView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    String? message,
    Object? heldAt = _Undefined,
    Object? pickupCode = _Undefined,
    Object? collectBy = _Undefined,
    Object? collectedAt = _Undefined,
  }) {
    return ClaimView(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      message: message ?? this.message,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      pickupCode: pickupCode is String? ? pickupCode : this.pickupCode,
      collectBy: collectBy is DateTime? ? collectBy : this.collectBy,
      collectedAt: collectedAt is DateTime? ? collectedAt : this.collectedAt,
    );
  }
}
