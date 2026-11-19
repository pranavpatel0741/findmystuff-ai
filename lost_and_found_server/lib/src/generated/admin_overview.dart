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

abstract class AdminOverview
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AdminOverview._({
    required this.receivedNotListed,
    required this.personalDetailsFlagged,
    required this.unverifiable,
    required this.detailsToCheck,
    required this.dueForDisposal,
    required this.claimsChallenged,
    required this.claimsInReview,
    required this.claimsNotVerified,
    required this.claimsReleased,
    required this.readyForPickup,
    required this.pickupOverdue,
    required this.claimsRejected,
    required this.openReports,
    required this.reportsWithNewMatches,
  });

  factory AdminOverview({
    required int receivedNotListed,
    required int personalDetailsFlagged,
    required int unverifiable,
    required int detailsToCheck,
    required int dueForDisposal,
    required int claimsChallenged,
    required int claimsInReview,
    required int claimsNotVerified,
    required int claimsReleased,
    required int readyForPickup,
    required int pickupOverdue,
    required int claimsRejected,
    required int openReports,
    required int reportsWithNewMatches,
  }) = _AdminOverviewImpl;

  factory AdminOverview.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminOverview(
      receivedNotListed: jsonSerialization['receivedNotListed'] as int,
      personalDetailsFlagged:
          jsonSerialization['personalDetailsFlagged'] as int,
      unverifiable: jsonSerialization['unverifiable'] as int,
      detailsToCheck: jsonSerialization['detailsToCheck'] as int,
      dueForDisposal: jsonSerialization['dueForDisposal'] as int,
      claimsChallenged: jsonSerialization['claimsChallenged'] as int,
      claimsInReview: jsonSerialization['claimsInReview'] as int,
      claimsNotVerified: jsonSerialization['claimsNotVerified'] as int,
      claimsReleased: jsonSerialization['claimsReleased'] as int,
      readyForPickup: jsonSerialization['readyForPickup'] as int,
      pickupOverdue: jsonSerialization['pickupOverdue'] as int,
      claimsRejected: jsonSerialization['claimsRejected'] as int,
      openReports: jsonSerialization['openReports'] as int,
      reportsWithNewMatches: jsonSerialization['reportsWithNewMatches'] as int,
    );
  }

  int receivedNotListed;

  int personalDetailsFlagged;

  int unverifiable;

  int detailsToCheck;

  int dueForDisposal;

  int claimsChallenged;

  int claimsInReview;

  int claimsNotVerified;

  int claimsReleased;

  int readyForPickup;

  int pickupOverdue;

  int claimsRejected;

  int openReports;

  int reportsWithNewMatches;

  /// Returns a shallow copy of this [AdminOverview]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AdminOverview copyWith({
    int? receivedNotListed,
    int? personalDetailsFlagged,
    int? unverifiable,
    int? detailsToCheck,
    int? dueForDisposal,
    int? claimsChallenged,
    int? claimsInReview,
    int? claimsNotVerified,
    int? claimsReleased,
    int? readyForPickup,
    int? pickupOverdue,
    int? claimsRejected,
    int? openReports,
    int? reportsWithNewMatches,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminOverview',
      'receivedNotListed': receivedNotListed,
      'personalDetailsFlagged': personalDetailsFlagged,
      'unverifiable': unverifiable,
      'detailsToCheck': detailsToCheck,
      'dueForDisposal': dueForDisposal,
      'claimsChallenged': claimsChallenged,
      'claimsInReview': claimsInReview,
      'claimsNotVerified': claimsNotVerified,
      'claimsReleased': claimsReleased,
      'readyForPickup': readyForPickup,
      'pickupOverdue': pickupOverdue,
      'claimsRejected': claimsRejected,
      'openReports': openReports,
      'reportsWithNewMatches': reportsWithNewMatches,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminOverview',
      'receivedNotListed': receivedNotListed,
      'personalDetailsFlagged': personalDetailsFlagged,
      'unverifiable': unverifiable,
      'detailsToCheck': detailsToCheck,
      'dueForDisposal': dueForDisposal,
      'claimsChallenged': claimsChallenged,
      'claimsInReview': claimsInReview,
      'claimsNotVerified': claimsNotVerified,
      'claimsReleased': claimsReleased,
      'readyForPickup': readyForPickup,
      'pickupOverdue': pickupOverdue,
      'claimsRejected': claimsRejected,
      'openReports': openReports,
      'reportsWithNewMatches': reportsWithNewMatches,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AdminOverviewImpl extends AdminOverview {
  _AdminOverviewImpl({
    required int receivedNotListed,
    required int personalDetailsFlagged,
    required int unverifiable,
    required int detailsToCheck,
    required int dueForDisposal,
    required int claimsChallenged,
    required int claimsInReview,
    required int claimsNotVerified,
    required int claimsReleased,
    required int readyForPickup,
    required int pickupOverdue,
    required int claimsRejected,
    required int openReports,
    required int reportsWithNewMatches,
  }) : super._(
         receivedNotListed: receivedNotListed,
         personalDetailsFlagged: personalDetailsFlagged,
         unverifiable: unverifiable,
         detailsToCheck: detailsToCheck,
         dueForDisposal: dueForDisposal,
         claimsChallenged: claimsChallenged,
         claimsInReview: claimsInReview,
         claimsNotVerified: claimsNotVerified,
         claimsReleased: claimsReleased,
         readyForPickup: readyForPickup,
         pickupOverdue: pickupOverdue,
         claimsRejected: claimsRejected,
         openReports: openReports,
         reportsWithNewMatches: reportsWithNewMatches,
       );

  /// Returns a shallow copy of this [AdminOverview]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AdminOverview copyWith({
    int? receivedNotListed,
    int? personalDetailsFlagged,
    int? unverifiable,
    int? detailsToCheck,
    int? dueForDisposal,
    int? claimsChallenged,
    int? claimsInReview,
    int? claimsNotVerified,
    int? claimsReleased,
    int? readyForPickup,
    int? pickupOverdue,
    int? claimsRejected,
    int? openReports,
    int? reportsWithNewMatches,
  }) {
    return AdminOverview(
      receivedNotListed: receivedNotListed ?? this.receivedNotListed,
      personalDetailsFlagged:
          personalDetailsFlagged ?? this.personalDetailsFlagged,
      unverifiable: unverifiable ?? this.unverifiable,
      detailsToCheck: detailsToCheck ?? this.detailsToCheck,
      dueForDisposal: dueForDisposal ?? this.dueForDisposal,
      claimsChallenged: claimsChallenged ?? this.claimsChallenged,
      claimsInReview: claimsInReview ?? this.claimsInReview,
      claimsNotVerified: claimsNotVerified ?? this.claimsNotVerified,
      claimsReleased: claimsReleased ?? this.claimsReleased,
      readyForPickup: readyForPickup ?? this.readyForPickup,
      pickupOverdue: pickupOverdue ?? this.pickupOverdue,
      claimsRejected: claimsRejected ?? this.claimsRejected,
      openReports: openReports ?? this.openReports,
      reportsWithNewMatches:
          reportsWithNewMatches ?? this.reportsWithNewMatches,
    );
  }
}
