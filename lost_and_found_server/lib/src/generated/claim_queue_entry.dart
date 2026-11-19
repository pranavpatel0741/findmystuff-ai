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

abstract class ClaimQueueEntry
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ClaimQueueEntry._({
    required this.claimId,
    required this.itemId,
    required this.category,
    required this.status,
    required this.openedAt,
    this.claimant,
    this.heldAt,
    this.collectBy,
    this.collectedAt,
  });

  factory ClaimQueueEntry({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) = _ClaimQueueEntryImpl;

  factory ClaimQueueEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClaimQueueEntry(
      claimId: jsonSerialization['claimId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      openedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['openedAt'],
      ),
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

  _i2.ClaimStatus status;

  DateTime openedAt;

  String? claimant;

  String? heldAt;

  DateTime? collectBy;

  DateTime? collectedAt;

  /// Returns a shallow copy of this [ClaimQueueEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ClaimQueueEntry copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClaimQueueEntry',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
      if (claimant != null) 'claimant': claimant,
      if (heldAt != null) 'heldAt': heldAt,
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ClaimQueueEntry',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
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

class _ClaimQueueEntryImpl extends ClaimQueueEntry {
  _ClaimQueueEntryImpl({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    String? claimant,
    String? heldAt,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         openedAt: openedAt,
         claimant: claimant,
         heldAt: heldAt,
         collectBy: collectBy,
         collectedAt: collectedAt,
       );

  /// Returns a shallow copy of this [ClaimQueueEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ClaimQueueEntry copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    Object? claimant = _Undefined,
    Object? heldAt = _Undefined,
    Object? collectBy = _Undefined,
    Object? collectedAt = _Undefined,
  }) {
    return ClaimQueueEntry(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      claimant: claimant is String? ? claimant : this.claimant,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      collectBy: collectBy is DateTime? ? collectBy : this.collectBy,
      collectedAt: collectedAt is DateTime? ? collectedAt : this.collectedAt,
    );
  }
}
