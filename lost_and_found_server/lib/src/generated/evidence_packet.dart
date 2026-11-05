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
import 'graded_answer.dart' as _i3;
import 'photo_check_view.dart' as _i4;
import 'match_note.dart' as _i5;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i6;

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
  });

  factory EvidencePacket({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    required String identity,
    required DateTime reportFiledAt,
    DateTime? firstPublicVisibility,
    required bool reportPredatesListing,
    required List<_i3.GradedAnswer> answers,
    required int consistent,
    required int required,
    required bool passed,
    required bool unverifiable,
    required bool contentsMatched,
    required int tier,
    required String tierReason,
    _i4.PhotoCheckView? photoCheck,
    required List<_i5.MatchNote> matchNotes,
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
      firstPublicVisibility: jsonSerialization['firstPublicVisibility'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstPublicVisibility'],
            ),
      reportPredatesListing: jsonSerialization['reportPredatesListing'] as bool,
      answers: _i6.Protocol().deserialize<List<_i3.GradedAnswer>>(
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
          : _i6.Protocol().deserialize<_i4.PhotoCheckView>(
              jsonSerialization['photoCheck'],
            ),
      matchNotes: _i6.Protocol().deserialize<List<_i5.MatchNote>>(
        jsonSerialization['matchNotes'],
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

  DateTime? firstPublicVisibility;

  bool reportPredatesListing;

  List<_i3.GradedAnswer> answers;

  int consistent;

  int required;

  bool passed;

  bool unverifiable;

  bool contentsMatched;

  int tier;

  String tierReason;

  _i4.PhotoCheckView? photoCheck;

  List<_i5.MatchNote> matchNotes;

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
    DateTime? firstPublicVisibility,
    bool? reportPredatesListing,
    List<_i3.GradedAnswer>? answers,
    int? consistent,
    int? required,
    bool? passed,
    bool? unverifiable,
    bool? contentsMatched,
    int? tier,
    String? tierReason,
    _i4.PhotoCheckView? photoCheck,
    List<_i5.MatchNote>? matchNotes,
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
    DateTime? firstPublicVisibility,
    required bool reportPredatesListing,
    required List<_i3.GradedAnswer> answers,
    required int consistent,
    required int required,
    required bool passed,
    required bool unverifiable,
    required bool contentsMatched,
    required int tier,
    required String tierReason,
    _i4.PhotoCheckView? photoCheck,
    required List<_i5.MatchNote> matchNotes,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         openedAt: openedAt,
         identity: identity,
         reportFiledAt: reportFiledAt,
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
    Object? firstPublicVisibility = _Undefined,
    bool? reportPredatesListing,
    List<_i3.GradedAnswer>? answers,
    int? consistent,
    int? required,
    bool? passed,
    bool? unverifiable,
    bool? contentsMatched,
    int? tier,
    String? tierReason,
    Object? photoCheck = _Undefined,
    List<_i5.MatchNote>? matchNotes,
  }) {
    return EvidencePacket(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      identity: identity ?? this.identity,
      reportFiledAt: reportFiledAt ?? this.reportFiledAt,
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
      photoCheck: photoCheck is _i4.PhotoCheckView?
          ? photoCheck
          : this.photoCheck?.copyWith(),
      matchNotes:
          matchNotes ?? this.matchNotes.map((e0) => e0.copyWith()).toList(),
    );
  }
}
