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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class AgentClaimView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AgentClaimView._({
    required this.claimId,
    required this.itemId,
    required this.category,
    required this.status,
    required this.openedAt,
    required this.questionsAsked,
    required this.consistent,
    required this.required,
    required this.passed,
    required this.tier,
    required this.tierReason,
    required this.reportPredatesListing,
    this.answers,
  });

  factory AgentClaimView({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    required int questionsAsked,
    required int consistent,
    required int required,
    required bool passed,
    required int tier,
    required String tierReason,
    required bool reportPredatesListing,
    List<_i3.GradedAnswer>? answers,
  }) = _AgentClaimViewImpl;

  factory AgentClaimView.fromJson(Map<String, dynamic> jsonSerialization) {
    return AgentClaimView(
      claimId: jsonSerialization['claimId'] as int,
      itemId: jsonSerialization['itemId'] as int,
      category: jsonSerialization['category'] as String,
      status: _i2.ClaimStatus.fromJson((jsonSerialization['status'] as String)),
      openedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['openedAt'],
      ),
      questionsAsked: jsonSerialization['questionsAsked'] as int,
      consistent: jsonSerialization['consistent'] as int,
      required: jsonSerialization['required'] as int,
      passed: jsonSerialization['passed'] as bool,
      tier: jsonSerialization['tier'] as int,
      tierReason: jsonSerialization['tierReason'] as String,
      reportPredatesListing: jsonSerialization['reportPredatesListing'] as bool,
      answers: jsonSerialization['answers'] == null
          ? null
          : _i4.Protocol().deserialize<List<_i3.GradedAnswer>>(
              jsonSerialization['answers'],
            ),
    );
  }

  int claimId;

  int itemId;

  String category;

  _i2.ClaimStatus status;

  DateTime openedAt;

  int questionsAsked;

  int consistent;

  int required;

  bool passed;

  int tier;

  String tierReason;

  bool reportPredatesListing;

  List<_i3.GradedAnswer>? answers;

  /// Returns a shallow copy of this [AgentClaimView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AgentClaimView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    int? questionsAsked,
    int? consistent,
    int? required,
    bool? passed,
    int? tier,
    String? tierReason,
    bool? reportPredatesListing,
    List<_i3.GradedAnswer>? answers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AgentClaimView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
      'questionsAsked': questionsAsked,
      'consistent': consistent,
      'required': required,
      'passed': passed,
      'tier': tier,
      'tierReason': tierReason,
      'reportPredatesListing': reportPredatesListing,
      if (answers != null)
        'answers': answers?.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AgentClaimView',
      'claimId': claimId,
      'itemId': itemId,
      'category': category,
      'status': status.toJson(),
      'openedAt': openedAt.toJson(),
      'questionsAsked': questionsAsked,
      'consistent': consistent,
      'required': required,
      'passed': passed,
      'tier': tier,
      'tierReason': tierReason,
      'reportPredatesListing': reportPredatesListing,
      if (answers != null)
        'answers': answers?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AgentClaimViewImpl extends AgentClaimView {
  _AgentClaimViewImpl({
    required int claimId,
    required int itemId,
    required String category,
    required _i2.ClaimStatus status,
    required DateTime openedAt,
    required int questionsAsked,
    required int consistent,
    required int required,
    required bool passed,
    required int tier,
    required String tierReason,
    required bool reportPredatesListing,
    List<_i3.GradedAnswer>? answers,
  }) : super._(
         claimId: claimId,
         itemId: itemId,
         category: category,
         status: status,
         openedAt: openedAt,
         questionsAsked: questionsAsked,
         consistent: consistent,
         required: required,
         passed: passed,
         tier: tier,
         tierReason: tierReason,
         reportPredatesListing: reportPredatesListing,
         answers: answers,
       );

  /// Returns a shallow copy of this [AgentClaimView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AgentClaimView copyWith({
    int? claimId,
    int? itemId,
    String? category,
    _i2.ClaimStatus? status,
    DateTime? openedAt,
    int? questionsAsked,
    int? consistent,
    int? required,
    bool? passed,
    int? tier,
    String? tierReason,
    bool? reportPredatesListing,
    Object? answers = _Undefined,
  }) {
    return AgentClaimView(
      claimId: claimId ?? this.claimId,
      itemId: itemId ?? this.itemId,
      category: category ?? this.category,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      questionsAsked: questionsAsked ?? this.questionsAsked,
      consistent: consistent ?? this.consistent,
      required: required ?? this.required,
      passed: passed ?? this.passed,
      tier: tier ?? this.tier,
      tierReason: tierReason ?? this.tierReason,
      reportPredatesListing:
          reportPredatesListing ?? this.reportPredatesListing,
      answers: answers is List<_i3.GradedAnswer>?
          ? answers
          : this.answers?.map((e0) => e0.copyWith()).toList(),
    );
  }
}
