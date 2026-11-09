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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class AgentItemView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AgentItemView._({
    required this.id,
    required this.category,
    required this.status,
    required this.location,
    this.heldAt,
    this.bin,
    required this.intakeDate,
    this.listedAt,
    required this.personalDetailsFlagged,
    required this.unverifiable,
    required this.dueForDisposal,
    this.sealedDetail,
  });

  factory AgentItemView({
    required int id,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? heldAt,
    String? bin,
    required DateTime intakeDate,
    DateTime? listedAt,
    required bool personalDetailsFlagged,
    required bool unverifiable,
    required bool dueForDisposal,
    List<String>? sealedDetail,
  }) = _AgentItemViewImpl;

  factory AgentItemView.fromJson(Map<String, dynamic> jsonSerialization) {
    return AgentItemView(
      id: jsonSerialization['id'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      location: jsonSerialization['location'] as String,
      heldAt: jsonSerialization['heldAt'] as String?,
      bin: jsonSerialization['bin'] as String?,
      intakeDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['intakeDate'],
      ),
      listedAt: jsonSerialization['listedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['listedAt']),
      personalDetailsFlagged:
          jsonSerialization['personalDetailsFlagged'] as bool,
      unverifiable: jsonSerialization['unverifiable'] as bool,
      dueForDisposal: jsonSerialization['dueForDisposal'] as bool,
      sealedDetail: jsonSerialization['sealedDetail'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['sealedDetail'],
            ),
    );
  }

  int id;

  String category;

  _i2.ItemStatus status;

  String location;

  String? heldAt;

  String? bin;

  DateTime intakeDate;

  DateTime? listedAt;

  bool personalDetailsFlagged;

  bool unverifiable;

  bool dueForDisposal;

  List<String>? sealedDetail;

  /// Returns a shallow copy of this [AgentItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AgentItemView copyWith({
    int? id,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    String? heldAt,
    String? bin,
    DateTime? intakeDate,
    DateTime? listedAt,
    bool? personalDetailsFlagged,
    bool? unverifiable,
    bool? dueForDisposal,
    List<String>? sealedDetail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AgentItemView',
      'id': id,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (heldAt != null) 'heldAt': heldAt,
      if (bin != null) 'bin': bin,
      'intakeDate': intakeDate.toJson(),
      if (listedAt != null) 'listedAt': listedAt?.toJson(),
      'personalDetailsFlagged': personalDetailsFlagged,
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      if (sealedDetail != null) 'sealedDetail': sealedDetail?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AgentItemView',
      'id': id,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (heldAt != null) 'heldAt': heldAt,
      if (bin != null) 'bin': bin,
      'intakeDate': intakeDate.toJson(),
      if (listedAt != null) 'listedAt': listedAt?.toJson(),
      'personalDetailsFlagged': personalDetailsFlagged,
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      if (sealedDetail != null) 'sealedDetail': sealedDetail?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AgentItemViewImpl extends AgentItemView {
  _AgentItemViewImpl({
    required int id,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? heldAt,
    String? bin,
    required DateTime intakeDate,
    DateTime? listedAt,
    required bool personalDetailsFlagged,
    required bool unverifiable,
    required bool dueForDisposal,
    List<String>? sealedDetail,
  }) : super._(
         id: id,
         category: category,
         status: status,
         location: location,
         heldAt: heldAt,
         bin: bin,
         intakeDate: intakeDate,
         listedAt: listedAt,
         personalDetailsFlagged: personalDetailsFlagged,
         unverifiable: unverifiable,
         dueForDisposal: dueForDisposal,
         sealedDetail: sealedDetail,
       );

  /// Returns a shallow copy of this [AgentItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AgentItemView copyWith({
    int? id,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    Object? heldAt = _Undefined,
    Object? bin = _Undefined,
    DateTime? intakeDate,
    Object? listedAt = _Undefined,
    bool? personalDetailsFlagged,
    bool? unverifiable,
    bool? dueForDisposal,
    Object? sealedDetail = _Undefined,
  }) {
    return AgentItemView(
      id: id ?? this.id,
      category: category ?? this.category,
      status: status ?? this.status,
      location: location ?? this.location,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      bin: bin is String? ? bin : this.bin,
      intakeDate: intakeDate ?? this.intakeDate,
      listedAt: listedAt is DateTime? ? listedAt : this.listedAt,
      personalDetailsFlagged:
          personalDetailsFlagged ?? this.personalDetailsFlagged,
      unverifiable: unverifiable ?? this.unverifiable,
      dueForDisposal: dueForDisposal ?? this.dueForDisposal,
      sealedDetail: sealedDetail is List<String>?
          ? sealedDetail
          : this.sealedDetail?.map((e0) => e0).toList(),
    );
  }
}
