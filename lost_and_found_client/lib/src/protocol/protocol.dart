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
import 'admin_item_view.dart' as _i2;
import 'admin_overview.dart' as _i3;
import 'agent_claim_view.dart' as _i4;
import 'agent_item_view.dart' as _i5;
import 'agent_kind.dart' as _i6;
import 'agent_not_allowed.dart' as _i7;
import 'agent_report_view.dart' as _i8;
import 'agent_token.dart' as _i9;
import 'agent_token_created.dart' as _i10;
import 'challenge_view.dart' as _i11;
import 'claim_queue_entry.dart' as _i12;
import 'claim_rejected.dart' as _i13;
import 'claim_status.dart' as _i14;
import 'claim_view.dart' as _i15;
import 'evidence_packet.dart' as _i16;
import 'google_place_details.dart' as _i17;
import 'google_place_prediction.dart' as _i18;
import 'grade_result.dart' as _i19;
import 'graded_answer.dart' as _i20;
import 'intake_flag.dart' as _i21;
import 'intake_rejected.dart' as _i22;
import 'item.dart' as _i23;
import 'item_public.dart' as _i24;
import 'item_status.dart' as _i25;
import 'item_summary.dart' as _i26;
import 'item_type.dart' as _i27;
import 'loss_field.dart' as _i28;
import 'loss_field_type.dart' as _i29;
import 'loss_report.dart' as _i30;
import 'loss_report_rejected.dart' as _i31;
import 'loss_report_result.dart' as _i32;
import 'loss_report_state.dart' as _i33;
import 'match_confirmation.dart' as _i34;
import 'match_note.dart' as _i35;
import 'match_outcome.dart' as _i36;
import 'photo_check_row.dart' as _i37;
import 'photo_check_status.dart' as _i38;
import 'photo_check_view.dart' as _i39;
import 'photo_match.dart' as _i40;
import 'private_detail.dart' as _i41;
import 'report_match.dart' as _i42;
import 'report_matches.dart' as _i43;
import 'report_view.dart' as _i44;
import 'retention_report.dart' as _i45;
import 'user_profile.dart' as _i46;
import 'package:lost_and_found_client/src/protocol/claim_queue_entry.dart'
    as _i47;
import 'package:lost_and_found_client/src/protocol/report_view.dart' as _i48;
import 'package:lost_and_found_client/src/protocol/admin_item_view.dart'
    as _i49;
import 'package:lost_and_found_client/src/protocol/agent_token.dart' as _i50;
import 'package:lost_and_found_client/src/protocol/claim_view.dart' as _i51;
import 'package:lost_and_found_client/src/protocol/google_place_prediction.dart'
    as _i52;
import 'package:lost_and_found_client/src/protocol/intake_flag.dart' as _i53;
import 'package:lost_and_found_client/src/protocol/item.dart' as _i54;
import 'package:lost_and_found_client/src/protocol/loss_field.dart' as _i55;
import 'package:lost_and_found_client/src/protocol/agent_report_view.dart'
    as _i56;
import 'package:lost_and_found_client/src/protocol/loss_report.dart' as _i57;
import 'package:lost_and_found_client/src/protocol/agent_item_view.dart'
    as _i58;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i59;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i60;
export 'admin_item_view.dart';
export 'admin_overview.dart';
export 'agent_claim_view.dart';
export 'agent_item_view.dart';
export 'agent_kind.dart';
export 'agent_not_allowed.dart';
export 'agent_report_view.dart';
export 'agent_token.dart';
export 'agent_token_created.dart';
export 'challenge_view.dart';
export 'claim_queue_entry.dart';
export 'claim_rejected.dart';
export 'claim_status.dart';
export 'claim_view.dart';
export 'evidence_packet.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
export 'grade_result.dart';
export 'graded_answer.dart';
export 'intake_flag.dart';
export 'intake_rejected.dart';
export 'item.dart';
export 'item_public.dart';
export 'item_status.dart';
export 'item_summary.dart';
export 'item_type.dart';
export 'loss_field.dart';
export 'loss_field_type.dart';
export 'loss_report.dart';
export 'loss_report_rejected.dart';
export 'loss_report_result.dart';
export 'loss_report_state.dart';
export 'match_confirmation.dart';
export 'match_note.dart';
export 'match_outcome.dart';
export 'photo_check_row.dart';
export 'photo_check_status.dart';
export 'photo_check_view.dart';
export 'photo_match.dart';
export 'private_detail.dart';
export 'report_match.dart';
export 'report_matches.dart';
export 'report_view.dart';
export 'retention_report.dart';
export 'user_profile.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AdminItemView) {
      return _i2.AdminItemView.fromJson(data) as T;
    }
    if (t == _i3.AdminOverview) {
      return _i3.AdminOverview.fromJson(data) as T;
    }
    if (t == _i4.AgentClaimView) {
      return _i4.AgentClaimView.fromJson(data) as T;
    }
    if (t == _i5.AgentItemView) {
      return _i5.AgentItemView.fromJson(data) as T;
    }
    if (t == _i6.AgentKind) {
      return _i6.AgentKind.fromJson(data) as T;
    }
    if (t == _i7.AgentNotAllowed) {
      return _i7.AgentNotAllowed.fromJson(data) as T;
    }
    if (t == _i8.AgentReportView) {
      return _i8.AgentReportView.fromJson(data) as T;
    }
    if (t == _i9.AgentToken) {
      return _i9.AgentToken.fromJson(data) as T;
    }
    if (t == _i10.AgentTokenCreated) {
      return _i10.AgentTokenCreated.fromJson(data) as T;
    }
    if (t == _i11.ChallengeView) {
      return _i11.ChallengeView.fromJson(data) as T;
    }
    if (t == _i12.ClaimQueueEntry) {
      return _i12.ClaimQueueEntry.fromJson(data) as T;
    }
    if (t == _i13.ClaimRejected) {
      return _i13.ClaimRejected.fromJson(data) as T;
    }
    if (t == _i14.ClaimStatus) {
      return _i14.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i15.ClaimView) {
      return _i15.ClaimView.fromJson(data) as T;
    }
    if (t == _i16.EvidencePacket) {
      return _i16.EvidencePacket.fromJson(data) as T;
    }
    if (t == _i17.GooglePlaceDetails) {
      return _i17.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i18.GooglePlacePrediction) {
      return _i18.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i19.GradeResult) {
      return _i19.GradeResult.fromJson(data) as T;
    }
    if (t == _i20.GradedAnswer) {
      return _i20.GradedAnswer.fromJson(data) as T;
    }
    if (t == _i21.IntakeFlag) {
      return _i21.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i22.IntakeRejected) {
      return _i22.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i23.Item) {
      return _i23.Item.fromJson(data) as T;
    }
    if (t == _i24.ItemPublic) {
      return _i24.ItemPublic.fromJson(data) as T;
    }
    if (t == _i25.ItemStatus) {
      return _i25.ItemStatus.fromJson(data) as T;
    }
    if (t == _i26.ItemSummary) {
      return _i26.ItemSummary.fromJson(data) as T;
    }
    if (t == _i27.ItemType) {
      return _i27.ItemType.fromJson(data) as T;
    }
    if (t == _i28.LossField) {
      return _i28.LossField.fromJson(data) as T;
    }
    if (t == _i29.LossFieldType) {
      return _i29.LossFieldType.fromJson(data) as T;
    }
    if (t == _i30.LossReport) {
      return _i30.LossReport.fromJson(data) as T;
    }
    if (t == _i31.LossReportRejected) {
      return _i31.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i32.LossReportResult) {
      return _i32.LossReportResult.fromJson(data) as T;
    }
    if (t == _i33.LossReportState) {
      return _i33.LossReportState.fromJson(data) as T;
    }
    if (t == _i34.MatchConfirmation) {
      return _i34.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i35.MatchNote) {
      return _i35.MatchNote.fromJson(data) as T;
    }
    if (t == _i36.MatchOutcome) {
      return _i36.MatchOutcome.fromJson(data) as T;
    }
    if (t == _i37.PhotoCheckRow) {
      return _i37.PhotoCheckRow.fromJson(data) as T;
    }
    if (t == _i38.PhotoCheckStatus) {
      return _i38.PhotoCheckStatus.fromJson(data) as T;
    }
    if (t == _i39.PhotoCheckView) {
      return _i39.PhotoCheckView.fromJson(data) as T;
    }
    if (t == _i40.PhotoMatch) {
      return _i40.PhotoMatch.fromJson(data) as T;
    }
    if (t == _i41.PrivateDetail) {
      return _i41.PrivateDetail.fromJson(data) as T;
    }
    if (t == _i42.ReportMatch) {
      return _i42.ReportMatch.fromJson(data) as T;
    }
    if (t == _i43.ReportMatches) {
      return _i43.ReportMatches.fromJson(data) as T;
    }
    if (t == _i44.ReportView) {
      return _i44.ReportView.fromJson(data) as T;
    }
    if (t == _i45.RetentionReport) {
      return _i45.RetentionReport.fromJson(data) as T;
    }
    if (t == _i46.UserProfile) {
      return _i46.UserProfile.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AdminItemView?>()) {
      return (data != null ? _i2.AdminItemView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.AdminOverview?>()) {
      return (data != null ? _i3.AdminOverview.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.AgentClaimView?>()) {
      return (data != null ? _i4.AgentClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.AgentItemView?>()) {
      return (data != null ? _i5.AgentItemView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AgentKind?>()) {
      return (data != null ? _i6.AgentKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.AgentNotAllowed?>()) {
      return (data != null ? _i7.AgentNotAllowed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AgentReportView?>()) {
      return (data != null ? _i8.AgentReportView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AgentToken?>()) {
      return (data != null ? _i9.AgentToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.AgentTokenCreated?>()) {
      return (data != null ? _i10.AgentTokenCreated.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.ChallengeView?>()) {
      return (data != null ? _i11.ChallengeView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.ClaimQueueEntry?>()) {
      return (data != null ? _i12.ClaimQueueEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.ClaimRejected?>()) {
      return (data != null ? _i13.ClaimRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.ClaimStatus?>()) {
      return (data != null ? _i14.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.ClaimView?>()) {
      return (data != null ? _i15.ClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.EvidencePacket?>()) {
      return (data != null ? _i16.EvidencePacket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.GooglePlaceDetails?>()) {
      return (data != null ? _i17.GooglePlaceDetails.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i18.GooglePlacePrediction?>()) {
      return (data != null ? _i18.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i19.GradeResult?>()) {
      return (data != null ? _i19.GradeResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.GradedAnswer?>()) {
      return (data != null ? _i20.GradedAnswer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.IntakeFlag?>()) {
      return (data != null ? _i21.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.IntakeRejected?>()) {
      return (data != null ? _i22.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.Item?>()) {
      return (data != null ? _i23.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.ItemPublic?>()) {
      return (data != null ? _i24.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.ItemStatus?>()) {
      return (data != null ? _i25.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.ItemSummary?>()) {
      return (data != null ? _i26.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.ItemType?>()) {
      return (data != null ? _i27.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.LossField?>()) {
      return (data != null ? _i28.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.LossFieldType?>()) {
      return (data != null ? _i29.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.LossReport?>()) {
      return (data != null ? _i30.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.LossReportRejected?>()) {
      return (data != null ? _i31.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i32.LossReportResult?>()) {
      return (data != null ? _i32.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.LossReportState?>()) {
      return (data != null ? _i33.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.MatchConfirmation?>()) {
      return (data != null ? _i34.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.MatchNote?>()) {
      return (data != null ? _i35.MatchNote.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.MatchOutcome?>()) {
      return (data != null ? _i36.MatchOutcome.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.PhotoCheckRow?>()) {
      return (data != null ? _i37.PhotoCheckRow.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.PhotoCheckStatus?>()) {
      return (data != null ? _i38.PhotoCheckStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.PhotoCheckView?>()) {
      return (data != null ? _i39.PhotoCheckView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.PhotoMatch?>()) {
      return (data != null ? _i40.PhotoMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.PrivateDetail?>()) {
      return (data != null ? _i41.PrivateDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.ReportMatch?>()) {
      return (data != null ? _i42.ReportMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.ReportMatches?>()) {
      return (data != null ? _i43.ReportMatches.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.ReportView?>()) {
      return (data != null ? _i44.ReportView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.RetentionReport?>()) {
      return (data != null ? _i45.RetentionReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.UserProfile?>()) {
      return (data != null ? _i46.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<_i21.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i21.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i41.PrivateDetail>) {
      return (data as List)
              .map((e) => deserialize<_i41.PrivateDetail>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i20.GradedAnswer>) {
      return (data as List)
              .map((e) => deserialize<_i20.GradedAnswer>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i20.GradedAnswer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i20.GradedAnswer>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i35.MatchNote>) {
      return (data as List).map((e) => deserialize<_i35.MatchNote>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i21.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i21.IntakeFlag>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_i28.LossField>) {
      return (data as List).map((e) => deserialize<_i28.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i26.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i26.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i37.PhotoCheckRow>) {
      return (data as List)
              .map((e) => deserialize<_i37.PhotoCheckRow>(e))
              .toList()
          as T;
    }
    if (t == List<_i42.ReportMatch>) {
      return (data as List)
              .map((e) => deserialize<_i42.ReportMatch>(e))
              .toList()
          as T;
    }
    if (t == List<_i47.ClaimQueueEntry>) {
      return (data as List)
              .map((e) => deserialize<_i47.ClaimQueueEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i48.ReportView>) {
      return (data as List).map((e) => deserialize<_i48.ReportView>(e)).toList()
          as T;
    }
    if (t == List<_i49.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i49.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == List<_i50.AgentToken>) {
      return (data as List).map((e) => deserialize<_i50.AgentToken>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i51.ClaimView>) {
      return (data as List).map((e) => deserialize<_i51.ClaimView>(e)).toList()
          as T;
    }
    if (t == List<_i52.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i52.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<_i53.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i53.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i54.Item>) {
      return (data as List).map((e) => deserialize<_i54.Item>(e)).toList() as T;
    }
    if (t == List<_i55.LossField>) {
      return (data as List).map((e) => deserialize<_i55.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i56.AgentReportView>) {
      return (data as List)
              .map((e) => deserialize<_i56.AgentReportView>(e))
              .toList()
          as T;
    }
    if (t == List<_i57.LossReport>) {
      return (data as List).map((e) => deserialize<_i57.LossReport>(e)).toList()
          as T;
    }
    if (t == List<_i58.AgentItemView>) {
      return (data as List)
              .map((e) => deserialize<_i58.AgentItemView>(e))
              .toList()
          as T;
    }
    try {
      return _i59.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i60.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AdminItemView => 'AdminItemView',
      _i3.AdminOverview => 'AdminOverview',
      _i4.AgentClaimView => 'AgentClaimView',
      _i5.AgentItemView => 'AgentItemView',
      _i6.AgentKind => 'AgentKind',
      _i7.AgentNotAllowed => 'AgentNotAllowed',
      _i8.AgentReportView => 'AgentReportView',
      _i9.AgentToken => 'AgentToken',
      _i10.AgentTokenCreated => 'AgentTokenCreated',
      _i11.ChallengeView => 'ChallengeView',
      _i12.ClaimQueueEntry => 'ClaimQueueEntry',
      _i13.ClaimRejected => 'ClaimRejected',
      _i14.ClaimStatus => 'ClaimStatus',
      _i15.ClaimView => 'ClaimView',
      _i16.EvidencePacket => 'EvidencePacket',
      _i17.GooglePlaceDetails => 'GooglePlaceDetails',
      _i18.GooglePlacePrediction => 'GooglePlacePrediction',
      _i19.GradeResult => 'GradeResult',
      _i20.GradedAnswer => 'GradedAnswer',
      _i21.IntakeFlag => 'IntakeFlag',
      _i22.IntakeRejected => 'IntakeRejected',
      _i23.Item => 'Item',
      _i24.ItemPublic => 'ItemPublic',
      _i25.ItemStatus => 'ItemStatus',
      _i26.ItemSummary => 'ItemSummary',
      _i27.ItemType => 'ItemType',
      _i28.LossField => 'LossField',
      _i29.LossFieldType => 'LossFieldType',
      _i30.LossReport => 'LossReport',
      _i31.LossReportRejected => 'LossReportRejected',
      _i32.LossReportResult => 'LossReportResult',
      _i33.LossReportState => 'LossReportState',
      _i34.MatchConfirmation => 'MatchConfirmation',
      _i35.MatchNote => 'MatchNote',
      _i36.MatchOutcome => 'MatchOutcome',
      _i37.PhotoCheckRow => 'PhotoCheckRow',
      _i38.PhotoCheckStatus => 'PhotoCheckStatus',
      _i39.PhotoCheckView => 'PhotoCheckView',
      _i40.PhotoMatch => 'PhotoMatch',
      _i41.PrivateDetail => 'PrivateDetail',
      _i42.ReportMatch => 'ReportMatch',
      _i43.ReportMatches => 'ReportMatches',
      _i44.ReportView => 'ReportView',
      _i45.RetentionReport => 'RetentionReport',
      _i46.UserProfile => 'UserProfile',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'lost_and_found.',
        '',
      );
    }

    switch (data) {
      case _i2.AdminItemView():
        return 'AdminItemView';
      case _i3.AdminOverview():
        return 'AdminOverview';
      case _i4.AgentClaimView():
        return 'AgentClaimView';
      case _i5.AgentItemView():
        return 'AgentItemView';
      case _i6.AgentKind():
        return 'AgentKind';
      case _i7.AgentNotAllowed():
        return 'AgentNotAllowed';
      case _i8.AgentReportView():
        return 'AgentReportView';
      case _i9.AgentToken():
        return 'AgentToken';
      case _i10.AgentTokenCreated():
        return 'AgentTokenCreated';
      case _i11.ChallengeView():
        return 'ChallengeView';
      case _i12.ClaimQueueEntry():
        return 'ClaimQueueEntry';
      case _i13.ClaimRejected():
        return 'ClaimRejected';
      case _i14.ClaimStatus():
        return 'ClaimStatus';
      case _i15.ClaimView():
        return 'ClaimView';
      case _i16.EvidencePacket():
        return 'EvidencePacket';
      case _i17.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i18.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i19.GradeResult():
        return 'GradeResult';
      case _i20.GradedAnswer():
        return 'GradedAnswer';
      case _i21.IntakeFlag():
        return 'IntakeFlag';
      case _i22.IntakeRejected():
        return 'IntakeRejected';
      case _i23.Item():
        return 'Item';
      case _i24.ItemPublic():
        return 'ItemPublic';
      case _i25.ItemStatus():
        return 'ItemStatus';
      case _i26.ItemSummary():
        return 'ItemSummary';
      case _i27.ItemType():
        return 'ItemType';
      case _i28.LossField():
        return 'LossField';
      case _i29.LossFieldType():
        return 'LossFieldType';
      case _i30.LossReport():
        return 'LossReport';
      case _i31.LossReportRejected():
        return 'LossReportRejected';
      case _i32.LossReportResult():
        return 'LossReportResult';
      case _i33.LossReportState():
        return 'LossReportState';
      case _i34.MatchConfirmation():
        return 'MatchConfirmation';
      case _i35.MatchNote():
        return 'MatchNote';
      case _i36.MatchOutcome():
        return 'MatchOutcome';
      case _i37.PhotoCheckRow():
        return 'PhotoCheckRow';
      case _i38.PhotoCheckStatus():
        return 'PhotoCheckStatus';
      case _i39.PhotoCheckView():
        return 'PhotoCheckView';
      case _i40.PhotoMatch():
        return 'PhotoMatch';
      case _i41.PrivateDetail():
        return 'PrivateDetail';
      case _i42.ReportMatch():
        return 'ReportMatch';
      case _i43.ReportMatches():
        return 'ReportMatches';
      case _i44.ReportView():
        return 'ReportView';
      case _i45.RetentionReport():
        return 'RetentionReport';
      case _i46.UserProfile():
        return 'UserProfile';
    }
    className = _i59.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i60.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AdminItemView') {
      return deserialize<_i2.AdminItemView>(data['data']);
    }
    if (dataClassName == 'AdminOverview') {
      return deserialize<_i3.AdminOverview>(data['data']);
    }
    if (dataClassName == 'AgentClaimView') {
      return deserialize<_i4.AgentClaimView>(data['data']);
    }
    if (dataClassName == 'AgentItemView') {
      return deserialize<_i5.AgentItemView>(data['data']);
    }
    if (dataClassName == 'AgentKind') {
      return deserialize<_i6.AgentKind>(data['data']);
    }
    if (dataClassName == 'AgentNotAllowed') {
      return deserialize<_i7.AgentNotAllowed>(data['data']);
    }
    if (dataClassName == 'AgentReportView') {
      return deserialize<_i8.AgentReportView>(data['data']);
    }
    if (dataClassName == 'AgentToken') {
      return deserialize<_i9.AgentToken>(data['data']);
    }
    if (dataClassName == 'AgentTokenCreated') {
      return deserialize<_i10.AgentTokenCreated>(data['data']);
    }
    if (dataClassName == 'ChallengeView') {
      return deserialize<_i11.ChallengeView>(data['data']);
    }
    if (dataClassName == 'ClaimQueueEntry') {
      return deserialize<_i12.ClaimQueueEntry>(data['data']);
    }
    if (dataClassName == 'ClaimRejected') {
      return deserialize<_i13.ClaimRejected>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i14.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'ClaimView') {
      return deserialize<_i15.ClaimView>(data['data']);
    }
    if (dataClassName == 'EvidencePacket') {
      return deserialize<_i16.EvidencePacket>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i17.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i18.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'GradeResult') {
      return deserialize<_i19.GradeResult>(data['data']);
    }
    if (dataClassName == 'GradedAnswer') {
      return deserialize<_i20.GradedAnswer>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i21.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i22.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i23.Item>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i24.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i25.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i26.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i27.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i28.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i29.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i30.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i31.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i32.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i33.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i34.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'MatchNote') {
      return deserialize<_i35.MatchNote>(data['data']);
    }
    if (dataClassName == 'MatchOutcome') {
      return deserialize<_i36.MatchOutcome>(data['data']);
    }
    if (dataClassName == 'PhotoCheckRow') {
      return deserialize<_i37.PhotoCheckRow>(data['data']);
    }
    if (dataClassName == 'PhotoCheckStatus') {
      return deserialize<_i38.PhotoCheckStatus>(data['data']);
    }
    if (dataClassName == 'PhotoCheckView') {
      return deserialize<_i39.PhotoCheckView>(data['data']);
    }
    if (dataClassName == 'PhotoMatch') {
      return deserialize<_i40.PhotoMatch>(data['data']);
    }
    if (dataClassName == 'PrivateDetail') {
      return deserialize<_i41.PrivateDetail>(data['data']);
    }
    if (dataClassName == 'ReportMatch') {
      return deserialize<_i42.ReportMatch>(data['data']);
    }
    if (dataClassName == 'ReportMatches') {
      return deserialize<_i43.ReportMatches>(data['data']);
    }
    if (dataClassName == 'ReportView') {
      return deserialize<_i44.ReportView>(data['data']);
    }
    if (dataClassName == 'RetentionReport') {
      return deserialize<_i45.RetentionReport>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i46.UserProfile>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i59.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i60.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
