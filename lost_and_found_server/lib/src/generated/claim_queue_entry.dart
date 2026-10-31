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
  });

  factory ClaimQueueEntry({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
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
    );
  }

  int claimId;

  int itemId;

  String category;

  _i2.ClaimStatus status;

  DateTime openedAt;

  /// Returns a shallow copy of this [ClaimQueueEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ClaimQueueEntry copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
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
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ClaimQueueEntryImpl extends ClaimQueueEntry {
  _ClaimQueueEntryImpl({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         openedAt: openedAt,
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
  }) {
    return ClaimQueueEntry(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
    );
  }
}
