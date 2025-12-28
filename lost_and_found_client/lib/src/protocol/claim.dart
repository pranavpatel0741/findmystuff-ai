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
import 'claim_status.dart' as _i2;
import 'package:lost_and_found_client/src/protocol/protocol.dart' as _i3;

abstract class Claim implements _i1.SerializableModel {
  Claim._({
    this.id,
    required this.itemId,
    required this.claimerId,
    required this.status,
    required this.notes,
    this.description,
    this.proofPhotos,
    this.contactEmail,
    this.contactPhone,
    this.rejectionReason,
  });

  factory Claim({
    int? id,
    required int itemId,
    required int claimerId,
    required _i2.ClaimStatus status,
    required String notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
  }) = _ClaimImpl;

  factory Claim.fromJson(Map<String, dynamic> jsonSerialization) {
    return Claim(
      id: jsonSerialization['id'] as int?,
      itemId: jsonSerialization['itemId'] as int,
      claimerId: jsonSerialization['claimerId'] as int,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      notes: jsonSerialization['notes'] as String,
      description: jsonSerialization['description'] as String?,
      proofPhotos: jsonSerialization['proofPhotos'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['proofPhotos'],
            ),
      contactEmail: jsonSerialization['contactEmail'] as String?,
      contactPhone: jsonSerialization['contactPhone'] as String?,
      rejectionReason: jsonSerialization['rejectionReason'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int itemId;

  int claimerId;

  _i2.ClaimStatus status;

  String notes;

  String? description;

  List<String>? proofPhotos;

  String? contactEmail;

  String? contactPhone;

  String? rejectionReason;

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Claim copyWith({
    int? id,
    int? itemId,
    int? claimerId,
    _i2.ClaimStatus? status,
    String? notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Claim',
      if (id != null) 'id': id,
      'itemId': itemId,
      'claimerId': claimerId,
      'status': status.toJson(),
      'notes': notes,
      if (description != null) 'description': description,
      if (proofPhotos != null) 'proofPhotos': proofPhotos?.toJson(),
      if (contactEmail != null) 'contactEmail': contactEmail,
      if (contactPhone != null) 'contactPhone': contactPhone,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClaimImpl extends Claim {
  _ClaimImpl({
    int? id,
    required int itemId,
    required int claimerId,
    required _i2.ClaimStatus status,
    required String notes,
    String? description,
    List<String>? proofPhotos,
    String? contactEmail,
    String? contactPhone,
    String? rejectionReason,
  }) : super._(
         id: id,
         itemId: itemId,
         claimerId: claimerId,
         status: status,
         notes: notes,
         description: description,
         proofPhotos: proofPhotos,
         contactEmail: contactEmail,
         contactPhone: contactPhone,
         rejectionReason: rejectionReason,
       );

  /// Returns a shallow copy of this [Claim]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Claim copyWith({
    Object? id = _Undefined,
    int? itemId,
    int? claimerId,
    _i2.ClaimStatus? status,
    String? notes,
    Object? description = _Undefined,
    Object? proofPhotos = _Undefined,
    Object? contactEmail = _Undefined,
    Object? contactPhone = _Undefined,
    Object? rejectionReason = _Undefined,
  }) {
    return Claim(
      id: id is int? ? id : this.id,
      itemId: itemId ?? this.itemId,
      claimerId: claimerId ?? this.claimerId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      description: description is String? ? description : this.description,
      proofPhotos: proofPhotos is List<String>?
          ? proofPhotos
          : this.proofPhotos?.map((e0) => e0).toList(),
      contactEmail: contactEmail is String? ? contactEmail : this.contactEmail,
      contactPhone: contactPhone is String? ? contactPhone : this.contactPhone,
      rejectionReason: rejectionReason is String?
          ? rejectionReason
          : this.rejectionReason,
    );
  }
}
