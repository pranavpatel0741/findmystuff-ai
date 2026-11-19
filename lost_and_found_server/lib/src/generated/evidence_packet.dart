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
import 'loss_field.dart' as _i3;
import 'graded_answer.dart' as _i4;
import 'photo_check_view.dart' as _i5;
import 'match_note.dart' as _i6;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i7;

abstract class EvidencePacket
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  EvidencePacket._({
    required this.claimId,
    required this.itemId,
    required this.category,
    required this.status,
    required this.openedAt,
    required this.identity,
    required this.reportFiledAt,
    required this.reportText,
    required this.reportFields,
    this.reportLostAt,
    required this.reportHasPhoto,
    this.firstPublicVisibility,
    required this.reportPredatesListing,
    required this.answers,
    required this.consistent,
    required this.required,
    required this.passed,
    required this.unverifiable,
    required this.contentsMatched,
    required this.tier,
    required this.tierReason,
    this.photoCheck,
    required this.matchNotes,
    this.collectBy,
    this.collectedAt,
  });

  factory EvidencePacket({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    required String identity,
    required DateTime reportFiledAt,
    required String reportText,
    required List<_i3.LossField> reportFields,
    DateTime? reportLostAt,
    required bool reportHasPhoto,
    DateTime? firstPublicVisibility,
    required bool reportPredatesListing,
    required List<_i4.GradedAnswer> answers,
    required int consistent,
    required int required,
    required bool passed,
    required bool unverifiable,
    required bool contentsMatched,
    required int tier,
    required String tierReason,
    _i5.PhotoCheckView? photoCheck,
    required List<_i6.MatchNote> matchNotes,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) = _EvidencePacketImpl;

  factory EvidencePacket.fromJson(Map<String, dynamic> jsonSerialization) {
    return EvidencePacket(
      claimId: jsonSerialization['claimId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      openedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['openedAt'],
      ),
      identity: jsonSerialization['identity'] as String,
      reportFiledAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['reportFiledAt'],
      ),
      reportText: jsonSerialization['reportText'] as String,
      reportFields: _i7.Protocol().deserialize<List<_i3.LossField>>(
        jsonSerialization['reportFields'],
      ),
      reportLostAt: jsonSerialization['reportLostAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['reportLostAt'],
            ),
      reportHasPhoto: jsonSerialization['reportHasPhoto'] as bool,
      firstPublicVisibility: jsonSerialization['firstPublicVisibility'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstPublicVisibility'],
            ),
      reportPredatesListing: jsonSerialization['reportPredatesListing'] as bool,
      answers: _i7.Protocol().deserialize<List<_i4.GradedAnswer>>(
        jsonSerialization['answers'],
      ),
      consistent: jsonSerialization['consistent'] as int,
      required: jsonSerialization['required'] as int,
      passed: jsonSerialization['passed'] as bool,
      unverifiable: jsonSerialization['unverifiable'] as bool,
      contentsMatched: jsonSerialization['contentsMatched'] as bool,
      tier: jsonSerialization['tier'] as int,
      tierReason: jsonSerialization['tierReason'] as String,
      photoCheck: jsonSerialization['photoCheck'] == null
          ? null
          : _i7.Protocol().deserialize<_i5.PhotoCheckView>(
              jsonSerialization['photoCheck'],
            ),
      matchNotes: _i7.Protocol().deserialize<List<_i6.MatchNote>>(
        jsonSerialization['matchNotes'],
      ),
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

  String identity;

  DateTime reportFiledAt;

  String reportText;

  List<_i3.LossField> reportFields;

  DateTime? reportLostAt;

  bool reportHasPhoto;

  DateTime? firstPublicVisibility;

  bool reportPredatesListing;

  List<_i4.GradedAnswer> answers;

  int consistent;

  int required;

  bool passed;

  bool unverifiable;

  bool contentsMatched;

  int tier;

  String tierReason;

  _i5.PhotoCheckView? photoCheck;

  List<_i6.MatchNote> matchNotes;

  DateTime? collectBy;

  DateTime? collectedAt;

  /// Returns a shallow copy of this [EvidencePacket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  EvidencePacket copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    String? identity,
    DateTime? reportFiledAt,
    String? reportText,
    List<_i3.LossField>? reportFields,
    DateTime? reportLostAt,
    bool? reportHasPhoto,
    DateTime? firstPublicVisibility,
    bool? reportPredatesListing,
    List<_i4.GradedAnswer>? answers,
    int? consistent,
    int? required,
    bool? passed,
    bool? unverifiable,
    bool? contentsMatched,
    int? tier,
    String? tierReason,
    _i5.PhotoCheckView? photoCheck,
    List<_i6.MatchNote>? matchNotes,
    DateTime? collectBy,
    DateTime? collectedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EvidencePacket',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
      'identity': identity,
      'reportFiledAt': reportFiledAt.toJson(),
      'reportText': reportText,
      'reportFields': reportFields.toJson(valueToJson: (v) => v.toJson()),
      if (reportLostAt != null) 'reportLostAt': reportLostAt?.toJson(),
      'reportHasPhoto': reportHasPhoto,
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      'reportPredatesListing': reportPredatesListing,
      'answers': answers.toJson(valueToJson: (v) => v.toJson()),
      'consistent': consistent,
      'required': required,
      'passed': passed,
      'unverifiable': unverifiable,
      'contentsMatched': contentsMatched,
      'tier': tier,
      'tierReason': tierReason,
      if (photoCheck != null) 'photoCheck': photoCheck?.toJson(),
      'matchNotes': matchNotes.toJson(valueToJson: (v) => v.toJson()),
      if (collectBy != null) 'collectBy': collectBy?.toJson(),
      if (collectedAt != null) 'collectedAt': collectedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'EvidencePacket',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
      'identity': identity,
      'reportFiledAt': reportFiledAt.toJson(),
      'reportText': reportText,
      'reportFields': reportFields.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (reportLostAt != null) 'reportLostAt': reportLostAt?.toJson(),
      'reportHasPhoto': reportHasPhoto,
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      'reportPredatesListing': reportPredatesListing,
      'answers': answers.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'consistent': consistent,
      'required': required,
      'passed': passed,
      'unverifiable': unverifiable,
      'contentsMatched': contentsMatched,
      'tier': tier,
      'tierReason': tierReason,
      if (photoCheck != null) 'photoCheck': photoCheck?.toJsonForProtocol(),
      'matchNotes': matchNotes.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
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

class _EvidencePacketImpl extends EvidencePacket {
  _EvidencePacketImpl({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    required String identity,
    required DateTime reportFiledAt,
    required String reportText,
    required List<_i3.LossField> reportFields,
    DateTime? reportLostAt,
    required bool reportHasPhoto,
    DateTime? firstPublicVisibility,
    required bool reportPredatesListing,
    required List<_i4.GradedAnswer> answers,
    required int consistent,
    required int required,
    required bool passed,
    required bool unverifiable,
    required bool contentsMatched,
    required int tier,
    required String tierReason,
    _i5.PhotoCheckView? photoCheck,
    required List<_i6.MatchNote> matchNotes,
    DateTime? collectBy,
    DateTime? collectedAt,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         openedAt: openedAt,
         identity: identity,
         reportFiledAt: reportFiledAt,
         reportText: reportText,
         reportFields: reportFields,
         reportLostAt: reportLostAt,
         reportHasPhoto: reportHasPhoto,
         firstPublicVisibility: firstPublicVisibility,
         reportPredatesListing: reportPredatesListing,
         answers: answers,
         consistent: consistent,
         required: required,
         passed: passed,
         unverifiable: unverifiable,
         contentsMatched: contentsMatched,
         tier: tier,
         tierReason: tierReason,
         photoCheck: photoCheck,
         matchNotes: matchNotes,
         collectBy: collectBy,
         collectedAt: collectedAt,
       );

  /// Returns a shallow copy of this [EvidencePacket]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  EvidencePacket copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    String? identity,
    DateTime? reportFiledAt,
    String? reportText,
    List<_i3.LossField>? reportFields,
    Object? reportLostAt = _Undefined,
    bool? reportHasPhoto,
    Object? firstPublicVisibility = _Undefined,
    bool? reportPredatesListing,
    List<_i4.GradedAnswer>? answers,
    int? consistent,
    int? required,
    bool? passed,
    bool? unverifiable,
    bool? contentsMatched,
    int? tier,
    String? tierReason,
    Object? photoCheck = _Undefined,
    List<_i6.MatchNote>? matchNotes,
    Object? collectBy = _Undefined,
    Object? collectedAt = _Undefined,
  }) {
    return EvidencePacket(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      identity: identity ?? this.identity,
      reportFiledAt: reportFiledAt ?? this.reportFiledAt,
      reportText: reportText ?? this.reportText,
      reportFields:
          reportFields ?? this.reportFields.map((e0) => e0.copyWith()).toList(),
      reportLostAt: reportLostAt is DateTime?
          ? reportLostAt
          : this.reportLostAt,
      reportHasPhoto: reportHasPhoto ?? this.reportHasPhoto,
      firstPublicVisibility: firstPublicVisibility is DateTime?
          ? firstPublicVisibility
          : this.firstPublicVisibility,
      reportPredatesListing:
          reportPredatesListing ?? this.reportPredatesListing,
      answers: answers ?? this.answers.map((e0) => e0.copyWith()).toList(),
      consistent: consistent ?? this.consistent,
      required: required ?? this.required,
      passed: passed ?? this.passed,
      unverifiable: unverifiable ?? this.unverifiable,
      contentsMatched: contentsMatched ?? this.contentsMatched,
      tier: tier ?? this.tier,
      tierReason: tierReason ?? this.tierReason,
      photoCheck: photoCheck is _i5.PhotoCheckView?
          ? photoCheck
          : this.photoCheck?.copyWith(),
      matchNotes:
          matchNotes ?? this.matchNotes.map((e0) => e0.copyWith()).toList(),
      collectBy: collectBy is DateTime? ? collectBy : this.collectBy,
      collectedAt: collectedAt is DateTime? ? collectedAt : this.collectedAt,
    );
  }
}
