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
import 'intake_flag.dart' as _i3;
import 'private_detail.dart' as _i4;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i5;

abstract class AdminItemView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminItemView._({
    required this.id,
    required this.category,
    required this.status,
    required this.location,
    this.bin,
    required this.flags,
    required this.intakeDate,
    this.firstPublicVisibility,
    this.blurredImageUrl,
    required this.features,
    required this.contentsInside,
    this.finderNote,
    required this.privateDetails,
    required this.personalDetailsInFrames,
    required this.unverifiable,
    required this.dueForDisposal,
    required this.purged,
  });

  factory AdminItemView({
    required int id,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? bin,
    required List<_i3.IntakeFlag> flags,
    required DateTime intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    required List<String> features,
    required List<String> contentsInside,
    String? finderNote,
    required List<_i4.PrivateDetail> privateDetails,
    required List<int> personalDetailsInFrames,
    required bool unverifiable,
    required bool dueForDisposal,
    required bool purged,
  }) = _AdminItemViewImpl;

  factory AdminItemView.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminItemView(
      id: jsonSerialization['id'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      location: jsonSerialization['location'] as String,
      bin: jsonSerialization['bin'] as String?,
      flags: _i5.Protocol().deserialize<List<_i3.IntakeFlag>>(
        jsonSerialization['flags'],
      ),
      intakeDate: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['intakeDate'],
      ),
      firstPublicVisibility: jsonSerialization['firstPublicVisibility'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstPublicVisibility'],
            ),
      blurredImageUrl: jsonSerialization['blurredImageUrl'] as String?,
      features: _i5.Protocol().deserialize<List<String>>(
        jsonSerialization['features'],
      ),
      contentsInside: _i5.Protocol().deserialize<List<String>>(
        jsonSerialization['contentsInside'],
      ),
      finderNote: jsonSerialization['finderNote'] as String?,
      privateDetails: _i5.Protocol().deserialize<List<_i4.PrivateDetail>>(
        jsonSerialization['privateDetails'],
      ),
      personalDetailsInFrames: _i5.Protocol().deserialize<List<int>>(
        jsonSerialization['personalDetailsInFrames'],
      ),
      unverifiable: jsonSerialization['unverifiable'] as bool,
      dueForDisposal: jsonSerialization['dueForDisposal'] as bool,
      purged: jsonSerialization['purged'] as bool,
    );
  }

  int id;

  String category;

  _i2.ItemStatus status;

  String location;

  String? bin;

  List<_i3.IntakeFlag> flags;

  DateTime intakeDate;

  DateTime? firstPublicVisibility;

  String? blurredImageUrl;

  List<String> features;

  List<String> contentsInside;

  String? finderNote;

  List<_i4.PrivateDetail> privateDetails;

  List<int> personalDetailsInFrames;

  bool unverifiable;

  bool dueForDisposal;

  bool purged;

  /// Returns a shallow copy of this [AdminItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminItemView copyWith({
    int? id,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    String? bin,
    List<_i3.IntakeFlag>? flags,
    DateTime? intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    List<String>? features,
    List<String>? contentsInside,
    String? finderNote,
    List<_i4.PrivateDetail>? privateDetails,
    List<int>? personalDetailsInFrames,
    bool? unverifiable,
    bool? dueForDisposal,
    bool? purged,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminItemView',
      'id': id,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (bin != null) 'bin': bin,
      'flags': flags.toJson(valueToJson: (v) => v.toJson()),
      'intakeDate': intakeDate.toJson(),
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'features': features.toJson(),
      'contentsInside': contentsInside.toJson(),
      if (finderNote != null) 'finderNote': finderNote,
      'privateDetails': privateDetails.toJson(valueToJson: (v) => v.toJson()),
      'personalDetailsInFrames': personalDetailsInFrames.toJson(),
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      'purged': purged,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminItemView',
      'id': id,
      'category': category,
      'status': status.toJson(),
      'location': location,
      if (bin != null) 'bin': bin,
      'flags': flags.toJson(valueToJson: (v) => v.toJson()),
      'intakeDate': intakeDate.toJson(),
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'features': features.toJson(),
      'contentsInside': contentsInside.toJson(),
      if (finderNote != null) 'finderNote': finderNote,
      'privateDetails': privateDetails.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'personalDetailsInFrames': personalDetailsInFrames.toJson(),
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      'purged': purged,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminItemViewImpl extends AdminItemView {
  _AdminItemViewImpl({
    required int id,
    required String category,
    required _i2.ItemStatus status,
    required String location,
    String? bin,
    required List<_i3.IntakeFlag> flags,
    required DateTime intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    required List<String> features,
    required List<String> contentsInside,
    String? finderNote,
    required List<_i4.PrivateDetail> privateDetails,
    required List<int> personalDetailsInFrames,
    required bool unverifiable,
    required bool dueForDisposal,
    required bool purged,
  }) : super._(
         id: id,
         category: category,
         status: status,
         location: location,
         bin: bin,
         flags: flags,
         intakeDate: intakeDate,
         firstPublicVisibility: firstPublicVisibility,
         blurredImageUrl: blurredImageUrl,
         features: features,
         contentsInside: contentsInside,
         finderNote: finderNote,
         privateDetails: privateDetails,
         personalDetailsInFrames: personalDetailsInFrames,
         unverifiable: unverifiable,
         dueForDisposal: dueForDisposal,
         purged: purged,
       );

  /// Returns a shallow copy of this [AdminItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminItemView copyWith({
    int? id,
    String? category,
    _i2.ItemStatus? status,
    String? location,
    Object? bin = _Undefined,
    List<_i3.IntakeFlag>? flags,
    DateTime? intakeDate,
    Object? firstPublicVisibility = _Undefined,
    Object? blurredImageUrl = _Undefined,
    List<String>? features,
    List<String>? contentsInside,
    Object? finderNote = _Undefined,
    List<_i4.PrivateDetail>? privateDetails,
    List<int>? personalDetailsInFrames,
    bool? unverifiable,
    bool? dueForDisposal,
    bool? purged,
  }) {
    return AdminItemView(
      id: id ?? this.id,
      category: category ?? this.category,
      status: status ?? this.status,
      location: location ?? this.location,
      bin: bin is String? ? bin : this.bin,
      flags: flags ?? this.flags.map((e0) => e0).toList(),
      intakeDate: intakeDate ?? this.intakeDate,
      firstPublicVisibility: firstPublicVisibility is DateTime?
          ? firstPublicVisibility
          : this.firstPublicVisibility,
      blurredImageUrl: blurredImageUrl is String?
          ? blurredImageUrl
          : this.blurredImageUrl,
      features: features ?? this.features.map((e0) => e0).toList(),
      contentsInside:
          contentsInside ?? this.contentsInside.map((e0) => e0).toList(),
      finderNote: finderNote is String? ? finderNote : this.finderNote,
      privateDetails:
          privateDetails ??
          this.privateDetails.map((e0) => e0.copyWith()).toList(),
      personalDetailsInFrames:
          personalDetailsInFrames ??
          this.personalDetailsInFrames.map((e0) => e0).toList(),
      unverifiable: unverifiable ?? this.unverifiable,
      dueForDisposal: dueForDisposal ?? this.dueForDisposal,
      purged: purged ?? this.purged,
    );
  }
}
