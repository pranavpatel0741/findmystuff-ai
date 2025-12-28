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

abstract class MatchConfirmation implements _i1.SerializableModel {
  MatchConfirmation._({
    this.id,
    required this.lostItemId,
    required this.foundItemId,
    required this.loserUserId,
    required this.finderUserId,
    this.matchRequestId,
    required this.confirmedAt,
    this.notes,
  });

  factory MatchConfirmation({
    int? id,
    required int lostItemId,
    required int foundItemId,
    required int loserUserId,
    required int finderUserId,
    int? matchRequestId,
    required DateTime confirmedAt,
    String? notes,
  }) = _MatchConfirmationImpl;

  factory MatchConfirmation.fromJson(Map<String, dynamic> jsonSerialization) {
    return MatchConfirmation(
      id: jsonSerialization['id'] as int?,
      lostItemId: jsonSerialization['lostItemId'] as int,
      foundItemId: jsonSerialization['foundItemId'] as int,
      loserUserId: jsonSerialization['loserUserId'] as int,
      finderUserId: jsonSerialization['finderUserId'] as int,
      matchRequestId: jsonSerialization['matchRequestId'] as int?,
      confirmedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['confirmedAt'],
      ),
      notes: jsonSerialization['notes'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int lostItemId;

  int foundItemId;

  int loserUserId;

  int finderUserId;

  int? matchRequestId;

  DateTime confirmedAt;

  String? notes;

  /// Returns a shallow copy of this [MatchConfirmation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  MatchConfirmation copyWith({
    int? id,
    int? lostItemId,
    int? foundItemId,
    int? loserUserId,
    int? finderUserId,
    int? matchRequestId,
    DateTime? confirmedAt,
    String? notes,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MatchConfirmation',
      if (id != null) 'id': id,
      'lostItemId': lostItemId,
      'foundItemId': foundItemId,
      'loserUserId': loserUserId,
      'finderUserId': finderUserId,
      if (matchRequestId != null) 'matchRequestId': matchRequestId,
      'confirmedAt': confirmedAt.toJson(),
      if (notes != null) 'notes': notes,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MatchConfirmationImpl extends MatchConfirmation {
  _MatchConfirmationImpl({
    int? id,
    required int lostItemId,
    required int foundItemId,
    required int loserUserId,
    required int finderUserId,
    int? matchRequestId,
    required DateTime confirmedAt,
    String? notes,
  }) : super._(
         id: id,
         lostItemId: lostItemId,
         foundItemId: foundItemId,
         loserUserId: loserUserId,
         finderUserId: finderUserId,
         matchRequestId: matchRequestId,
         confirmedAt: confirmedAt,
         notes: notes,
       );

  /// Returns a shallow copy of this [MatchConfirmation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  MatchConfirmation copyWith({
    Object? id = _Undefined,
    int? lostItemId,
    int? foundItemId,
    int? loserUserId,
    int? finderUserId,
    Object? matchRequestId = _Undefined,
    DateTime? confirmedAt,
    Object? notes = _Undefined,
  }) {
    return MatchConfirmation(
      id: id is int? ? id : this.id,
      lostItemId: lostItemId ?? this.lostItemId,
      foundItemId: foundItemId ?? this.foundItemId,
      loserUserId: loserUserId ?? this.loserUserId,
      finderUserId: finderUserId ?? this.finderUserId,
      matchRequestId: matchRequestId is int?
          ? matchRequestId
          : this.matchRequestId,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      notes: notes is String? ? notes : this.notes,
    );
  }
}
