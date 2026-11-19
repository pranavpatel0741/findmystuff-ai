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
import 'item_status.dart' as _i2;
import 'match_note.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class ReportMatch
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ReportMatch._({
    required this.itemId,
    required this.category,
    required this.status,
    required this.location,
    this.heldAt,
    required this.atMyDesk,
    this.invitedAt,
    required this.newSinceSearch,
    required this.intakeDate,
    this.blurredImageUrl,
    required this.notes,
    this.claimId,
  });

  factory ReportMatch({
    required int itemId,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? heldAt,
    required bool atMyDesk,
    DateTime? invitedAt,
    required bool newSinceSearch,
    required DateTime intakeDate,
    String? blurredImageUrl,
    required List<_i3.MatchNote> notes,
    int? claimId,
  }) = _ReportMatchImpl;

  factory ReportMatch.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReportMatch(
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      location: jsonSerialization['location'] as String,
      heldAt: jsonSerialization['heldAt'] as String?,
      atMyDesk: jsonSerialization['atMyDesk'] as bool,
      invitedAt: jsonSerialization['invitedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['invitedAt']),
      newSinceSearch: jsonSerialization['newSinceSearch'] as bool,
      intakeDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['intakeDate'],
      ),
      blurredImageUrl: jsonSerialization['blurredImageUrl'] as String?,
      notes: _i4.Protocol().deserialize<List<_i3.MatchNote>>(
        jsonSerialization['notes'],
      ),
      claimId: jsonSerialization['claimId'] as int?,
    );
  }

  int itemId;

  String category;

  _i2.ItemStatus status;

  String location;

  String? heldAt;

  bool atMyDesk;

  DateTime? invitedAt;

  bool newSinceSearch;

  DateTime intakeDate;

  String? blurredImageUrl;

  List<_i3.MatchNote> notes;

  int? claimId;

  /// Returns a shallow copy of this [ReportMatch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReportMatch copyWith({
    int? itemId,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    String? heldAt,
    bool? atMyDesk,
    DateTime? invitedAt,
    bool? newSinceSearch,
    DateTime? intakeDate,
    String? blurredImageUrl,
    List<_i3.MatchNote>? notes,
    int? claimId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReportMatch',
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (heldAt != null) 'heldAt': heldAt,
      'atMyDesk': atMyDesk,
      if (invitedAt != null) 'invitedAt': invitedAt?.toJson(),
      'newSinceSearch': newSinceSearch,
      'intakeDate': intakeDate.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'notes': notes.toJson(valueToJson: (v) => v.toJson()),
      if (claimId != null) 'claimId': claimId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReportMatch',
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (heldAt != null) 'heldAt': heldAt,
      'atMyDesk': atMyDesk,
      if (invitedAt != null) 'invitedAt': invitedAt?.toJson(),
      'newSinceSearch': newSinceSearch,
      'intakeDate': intakeDate.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'notes': notes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (claimId != null) 'claimId': claimId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReportMatchImpl extends ReportMatch {
  _ReportMatchImpl({
    required int itemId,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? heldAt,
    required bool atMyDesk,
    DateTime? invitedAt,
    required bool newSinceSearch,
    required DateTime intakeDate,
    String? blurredImageUrl,
    required List<_i3.MatchNote> notes,
    int? claimId,
  }) : super._(
         itemId: itemId,
         category: category,
         status: status,
         location: location,
         heldAt: heldAt,
         atMyDesk: atMyDesk,
         invitedAt: invitedAt,
         newSinceSearch: newSinceSearch,
         intakeDate: intakeDate,
         blurredImageUrl: blurredImageUrl,
         notes: notes,
         claimId: claimId,
       );

  /// Returns a shallow copy of this [ReportMatch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReportMatch copyWith({
    int? itemId,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    Object? heldAt = _Undefined,
    bool? atMyDesk,
    Object? invitedAt = _Undefined,
    bool? newSinceSearch,
    DateTime? intakeDate,
    Object? blurredImageUrl = _Undefined,
    List<_i3.MatchNote>? notes,
    Object? claimId = _Undefined,
  }) {
    return ReportMatch(
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      location: location ?? this.location,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      atMyDesk: atMyDesk ?? this.atMyDesk,
      invitedAt: invitedAt is DateTime? ? invitedAt : this.invitedAt,
      newSinceSearch: newSinceSearch ?? this.newSinceSearch,
      intakeDate: intakeDate ?? this.intakeDate,
      blurredImageUrl: blurredImageUrl is String?
          ? blurredImageUrl
          : this.blurredImageUrl,
      notes: notes ?? this.notes.map((e0) => e0.copyWith()).toList(),
      claimId: claimId is int? ? claimId : this.claimId,
    );
  }
}
