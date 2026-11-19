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
import 'item_analysis.dart' as _i5;
import 'detail_check.dart' as _i6;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i7;

abstract class AdminItemView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminItemView._({
    required this.id,
    required this.category,
    this.colour,
    required this.status,
    required this.location,
    this.deskId,
    this.heldAt,
    required this.atMyDesk,
    required this.seesDetails,
    this.bin,
    required this.flags,
    required this.intakeDate,
    this.firstPublicVisibility,
    this.blurredImageUrl,
    required this.features,
    required this.contentsInside,
    this.finderNote,
    this.finderEmail,
    required this.privateDetails,
    this.analysis,
    required this.checks,
    required this.personalDetailsInFrames,
    required this.unverifiable,
    required this.dueForDisposal,
    required this.purged,
    this.handedOverInPerson,
  });

  factory AdminItemView({
    required int id,
    required String category,
    String? colour,
    required _i2.ItemStatus status,
    required String location,
    int? deskId,
    String? heldAt,
    required bool atMyDesk,
    required bool seesDetails,
    String? bin,
    required List<_i3.IntakeFlag> flags,
    required DateTime intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    required List<String> features,
    required List<String> contentsInside,
    String? finderNote,
    String? finderEmail,
    required List<_i4.PrivateDetail> privateDetails,
    _i5.ItemAnalysis? analysis,
    required List<_i6.DetailCheck> checks,
    required List<int> personalDetailsInFrames,
    required bool unverifiable,
    required bool dueForDisposal,
    required bool purged,
    String? handedOverInPerson,
  }) = _AdminItemViewImpl;

  factory AdminItemView.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminItemView(
      id: jsonSerialization['id'] as int,
      category: jsonSerialization['category'] as String,
      colour: jsonSerialization['colour'] as String?,
      status: _i2.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      location: jsonSerialization['location'] as String,
      deskId: jsonSerialization['deskId'] as int?,
      heldAt: jsonSerialization['heldAt'] as String?,
      atMyDesk: jsonSerialization['atMyDesk'] as bool,
      seesDetails: jsonSerialization['seesDetails'] as bool,
      bin: jsonSerialization['bin'] as String?,
      flags: _i7.Protocol().deserialize<List<_i3.IntakeFlag>>(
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
      features: _i7.Protocol().deserialize<List<String>>(
        jsonSerialization['features'],
      ),
      contentsInside: _i7.Protocol().deserialize<List<String>>(
        jsonSerialization['contentsInside'],
      ),
      finderNote: jsonSerialization['finderNote'] as String?,
      finderEmail: jsonSerialization['finderEmail'] as String?,
      privateDetails: _i7.Protocol().deserialize<List<_i4.PrivateDetail>>(
        jsonSerialization['privateDetails'],
      ),
      analysis: jsonSerialization['analysis'] == null
          ? null
          : _i7.Protocol().deserialize<_i5.ItemAnalysis>(
              jsonSerialization['analysis'],
            ),
      checks: _i7.Protocol().deserialize<List<_i6.DetailCheck>>(
        jsonSerialization['checks'],
      ),
      personalDetailsInFrames: _i7.Protocol().deserialize<List<int>>(
        jsonSerialization['personalDetailsInFrames'],
      ),
      unverifiable: jsonSerialization['unverifiable'] as bool,
      dueForDisposal: jsonSerialization['dueForDisposal'] as bool,
      purged: jsonSerialization['purged'] as bool,
      handedOverInPerson: jsonSerialization['handedOverInPerson'] as String?,
    );
  }

  int id;

  String category;

  String? colour;

  _i2.ItemStatus status;

  String location;

  int? deskId;

  String? heldAt;

  bool atMyDesk;

  bool seesDetails;

  String? bin;

  List<_i3.IntakeFlag> flags;

  DateTime intakeDate;

  DateTime? firstPublicVisibility;

  String? blurredImageUrl;

  List<String> features;

  List<String> contentsInside;

  String? finderNote;

  String? finderEmail;

  List<_i4.PrivateDetail> privateDetails;

  _i5.ItemAnalysis? analysis;

  List<_i6.DetailCheck> checks;

  List<int> personalDetailsInFrames;

  bool unverifiable;

  bool dueForDisposal;

  bool purged;

  String? handedOverInPerson;

  /// Returns a shallow copy of this [AdminItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminItemView copyWith({
    int? id,
    String? category,
    String? colour,
    _i2.ItemStatus? status,
    String? location,
    int? deskId,
    String? heldAt,
    bool? atMyDesk,
    bool? seesDetails,
    String? bin,
    List<_i3.IntakeFlag>? flags,
    DateTime? intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    List<String>? features,
    List<String>? contentsInside,
    String? finderNote,
    String? finderEmail,
    List<_i4.PrivateDetail>? privateDetails,
    _i5.ItemAnalysis? analysis,
    List<_i6.DetailCheck>? checks,
    List<int>? personalDetailsInFrames,
    bool? unverifiable,
    bool? dueForDisposal,
    bool? purged,
    String? handedOverInPerson,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminItemView',
      'id': id,
      'category': category,
      if (colour != null) 'colour': colour,
      'status': status.toJson(),
      'location': location,
      if (deskId != null) 'deskId': deskId,
      if (heldAt != null) 'heldAt': heldAt,
      'atMyDesk': atMyDesk,
      'seesDetails': seesDetails,
      if (bin != null) 'bin': bin,
      'flags': flags.toJson(valueToJson: (v) => v.toJson()),
      'intakeDate': intakeDate.toJson(),
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'features': features.toJson(),
      'contentsInside': contentsInside.toJson(),
      if (finderNote != null) 'finderNote': finderNote,
      if (finderEmail != null) 'finderEmail': finderEmail,
      'privateDetails': privateDetails.toJson(valueToJson: (v) => v.toJson()),
      if (analysis != null) 'analysis': analysis?.toJson(),
      'checks': checks.toJson(valueToJson: (v) => v.toJson()),
      'personalDetailsInFrames': personalDetailsInFrames.toJson(),
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      'purged': purged,
      if (handedOverInPerson != null) 'handedOverInPerson': handedOverInPerson,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminItemView',
      'id': id,
      'category': category,
      if (colour != null) 'colour': colour,
      'status': status.toJson(),
      'location': location,
      if (deskId != null) 'deskId': deskId,
      if (heldAt != null) 'heldAt': heldAt,
      'atMyDesk': atMyDesk,
      'seesDetails': seesDetails,
      if (bin != null) 'bin': bin,
      'flags': flags.toJson(valueToJson: (v) => v.toJson()),
      'intakeDate': intakeDate.toJson(),
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (blurredImageUrl != null) 'blurredImageUrl': blurredImageUrl,
      'features': features.toJson(),
      'contentsInside': contentsInside.toJson(),
      if (finderNote != null) 'finderNote': finderNote,
      if (finderEmail != null) 'finderEmail': finderEmail,
      'privateDetails': privateDetails.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (analysis != null) 'analysis': analysis?.toJsonForProtocol(),
      'checks': checks.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'personalDetailsInFrames': personalDetailsInFrames.toJson(),
      'unverifiable': unverifiable,
      'dueForDisposal': dueForDisposal,
      'purged': purged,
      if (handedOverInPerson != null) 'handedOverInPerson': handedOverInPerson,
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
    String? colour,
    required _i2.ItemStatus status,
    required String location,
    int? deskId,
    String? heldAt,
    required bool atMyDesk,
    required bool seesDetails,
    String? bin,
    required List<_i3.IntakeFlag> flags,
    required DateTime intakeDate,
    DateTime? firstPublicVisibility,
    String? blurredImageUrl,
    required List<String> features,
    required List<String> contentsInside,
    String? finderNote,
    String? finderEmail,
    required List<_i4.PrivateDetail> privateDetails,
    _i5.ItemAnalysis? analysis,
    required List<_i6.DetailCheck> checks,
    required List<int> personalDetailsInFrames,
    required bool unverifiable,
    required bool dueForDisposal,
    required bool purged,
    String? handedOverInPerson,
  }) : super._(
         id: id,
         category: category,
         colour: colour,
         status: status,
         location: location,
         deskId: deskId,
         heldAt: heldAt,
         atMyDesk: atMyDesk,
         seesDetails: seesDetails,
         bin: bin,
         flags: flags,
         intakeDate: intakeDate,
         firstPublicVisibility: firstPublicVisibility,
         blurredImageUrl: blurredImageUrl,
         features: features,
         contentsInside: contentsInside,
         finderNote: finderNote,
         finderEmail: finderEmail,
         privateDetails: privateDetails,
         analysis: analysis,
         checks: checks,
         personalDetailsInFrames: personalDetailsInFrames,
         unverifiable: unverifiable,
         dueForDisposal: dueForDisposal,
         purged: purged,
         handedOverInPerson: handedOverInPerson,
       );

  /// Returns a shallow copy of this [AdminItemView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminItemView copyWith({
    int? id,
    String? category,
    Object? colour = _Undefined,
    _i2.ItemStatus? status,
    String? location,
    Object? deskId = _Undefined,
    Object? heldAt = _Undefined,
    bool? atMyDesk,
    bool? seesDetails,
    Object? bin = _Undefined,
    List<_i3.IntakeFlag>? flags,
    DateTime? intakeDate,
    Object? firstPublicVisibility = _Undefined,
    Object? blurredImageUrl = _Undefined,
    List<String>? features,
    List<String>? contentsInside,
    Object? finderNote = _Undefined,
    Object? finderEmail = _Undefined,
    List<_i4.PrivateDetail>? privateDetails,
    Object? analysis = _Undefined,
    List<_i6.DetailCheck>? checks,
    List<int>? personalDetailsInFrames,
    bool? unverifiable,
    bool? dueForDisposal,
    bool? purged,
    Object? handedOverInPerson = _Undefined,
  }) {
    return AdminItemView(
      id: id ?? this.id,
      category: category ?? this.category,
      colour: colour is String? ? colour : this.colour,
      status: status ?? this.status,
      location: location ?? this.location,
      deskId: deskId is int? ? deskId : this.deskId,
      heldAt: heldAt is String? ? heldAt : this.heldAt,
      atMyDesk: atMyDesk ?? this.atMyDesk,
      seesDetails: seesDetails ?? this.seesDetails,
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
      finderEmail: finderEmail is String? ? finderEmail : this.finderEmail,
      privateDetails:
          privateDetails ??
          this.privateDetails.map((e0) => e0.copyWith()).toList(),
      analysis: analysis is _i5.ItemAnalysis?
          ? analysis
          : this.analysis?.copyWith(),
      checks: checks ?? this.checks.map((e0) => e0.copyWith()).toList(),
      personalDetailsInFrames:
          personalDetailsInFrames ??
          this.personalDetailsInFrames.map((e0) => e0).toList(),
      unverifiable: unverifiable ?? this.unverifiable,
      dueForDisposal: dueForDisposal ?? this.dueForDisposal,
      purged: purged ?? this.purged,
      handedOverInPerson: handedOverInPerson is String?
          ? handedOverInPerson
          : this.handedOverInPerson,
    );
  }
}
