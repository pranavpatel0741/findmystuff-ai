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
import 'claim_end.dart' as _i12;
import 'claim_photos.dart' as _i13;
import 'claim_queue_entry.dart' as _i14;
import 'claim_rejected.dart' as _i15;
import 'claim_status.dart' as _i16;
import 'claim_view.dart' as _i17;
import 'desk_info.dart' as _i18;
import 'desk_invite_view.dart' as _i19;
import 'desk_view.dart' as _i20;
import 'detail_check.dart' as _i21;
import 'detail_verdict.dart' as _i22;
import 'evidence_packet.dart' as _i23;
import 'google_place_details.dart' as _i24;
import 'google_place_prediction.dart' as _i25;
import 'grade_result.dart' as _i26;
import 'graded_answer.dart' as _i27;
import 'intake_flag.dart' as _i28;
import 'intake_rejected.dart' as _i29;
import 'inventory_search.dart' as _i30;
import 'item.dart' as _i31;
import 'item_analysis.dart' as _i32;
import 'item_photos.dart' as _i33;
import 'item_public.dart' as _i34;
import 'item_status.dart' as _i35;
import 'item_summary.dart' as _i36;
import 'item_type.dart' as _i37;
import 'loss_field.dart' as _i38;
import 'loss_field_type.dart' as _i39;
import 'loss_report.dart' as _i40;
import 'loss_report_rejected.dart' as _i41;
import 'loss_report_result.dart' as _i42;
import 'loss_report_state.dart' as _i43;
import 'match_confirmation.dart' as _i44;
import 'match_note.dart' as _i45;
import 'match_outcome.dart' as _i46;
import 'notice_kind.dart' as _i47;
import 'notice_view.dart' as _i48;
import 'people_view.dart' as _i49;
import 'person_view.dart' as _i50;
import 'photo_check_row.dart' as _i51;
import 'photo_check_status.dart' as _i52;
import 'photo_check_view.dart' as _i53;
import 'photo_match.dart' as _i54;
import 'pickup_view.dart' as _i55;
import 'private_detail.dart' as _i56;
import 'report_match.dart' as _i57;
import 'report_matches.dart' as _i58;
import 'report_view.dart' as _i59;
import 'retention_report.dart' as _i60;
import 'seen_detail.dart' as _i61;
import 'sign_up_closed.dart' as _i62;
import 'staff_desks.dart' as _i63;
import 'user_profile.dart' as _i64;
import 'package:lost_and_found_client/src/protocol/claim_queue_entry.dart'
    as _i65;
import 'package:lost_and_found_client/src/protocol/report_view.dart' as _i66;
import 'package:lost_and_found_client/src/protocol/admin_item_view.dart'
    as _i67;
import 'package:lost_and_found_client/src/protocol/match_note.dart' as _i68;
import 'package:lost_and_found_client/src/protocol/agent_token.dart' as _i69;
import 'package:lost_and_found_client/src/protocol/claim_view.dart' as _i70;
import 'package:lost_and_found_client/src/protocol/desk_invite_view.dart'
    as _i71;
import 'package:lost_and_found_client/src/protocol/desk_info.dart' as _i72;
import 'package:lost_and_found_client/src/protocol/google_place_prediction.dart'
    as _i73;
import 'package:lost_and_found_client/src/protocol/intake_flag.dart' as _i74;
import 'package:lost_and_found_client/src/protocol/notice_view.dart' as _i75;
import 'package:lost_and_found_client/src/protocol/loss_field.dart' as _i76;
import 'package:lost_and_found_client/src/protocol/agent_report_view.dart'
    as _i77;
import 'package:lost_and_found_client/src/protocol/loss_report.dart' as _i78;
import 'package:lost_and_found_client/src/protocol/agent_item_view.dart'
    as _i79;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i80;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i81;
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
export 'claim_end.dart';
export 'claim_photos.dart';
export 'claim_queue_entry.dart';
export 'claim_rejected.dart';
export 'claim_status.dart';
export 'claim_view.dart';
export 'desk_info.dart';
export 'desk_invite_view.dart';
export 'desk_view.dart';
export 'detail_check.dart';
export 'detail_verdict.dart';
export 'evidence_packet.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
export 'grade_result.dart';
export 'graded_answer.dart';
export 'intake_flag.dart';
export 'intake_rejected.dart';
export 'inventory_search.dart';
export 'item.dart';
export 'item_analysis.dart';
export 'item_photos.dart';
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
export 'notice_kind.dart';
export 'notice_view.dart';
export 'people_view.dart';
export 'person_view.dart';
export 'photo_check_row.dart';
export 'photo_check_status.dart';
export 'photo_check_view.dart';
export 'photo_match.dart';
export 'pickup_view.dart';
export 'private_detail.dart';
export 'report_match.dart';
export 'report_matches.dart';
export 'report_view.dart';
export 'retention_report.dart';
export 'seen_detail.dart';
export 'sign_up_closed.dart';
export 'staff_desks.dart';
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
    if (t == _i12.ClaimEnd) {
      return _i12.ClaimEnd.fromJson(data) as T;
    }
    if (t == _i13.ClaimPhotos) {
      return _i13.ClaimPhotos.fromJson(data) as T;
    }
    if (t == _i14.ClaimQueueEntry) {
      return _i14.ClaimQueueEntry.fromJson(data) as T;
    }
    if (t == _i15.ClaimRejected) {
      return _i15.ClaimRejected.fromJson(data) as T;
    }
    if (t == _i16.ClaimStatus) {
      return _i16.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i17.ClaimView) {
      return _i17.ClaimView.fromJson(data) as T;
    }
    if (t == _i18.DeskInfo) {
      return _i18.DeskInfo.fromJson(data) as T;
    }
    if (t == _i19.DeskInviteView) {
      return _i19.DeskInviteView.fromJson(data) as T;
    }
    if (t == _i20.DeskView) {
      return _i20.DeskView.fromJson(data) as T;
    }
    if (t == _i21.DetailCheck) {
      return _i21.DetailCheck.fromJson(data) as T;
    }
    if (t == _i22.DetailVerdict) {
      return _i22.DetailVerdict.fromJson(data) as T;
    }
    if (t == _i23.EvidencePacket) {
      return _i23.EvidencePacket.fromJson(data) as T;
    }
    if (t == _i24.GooglePlaceDetails) {
      return _i24.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i25.GooglePlacePrediction) {
      return _i25.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i26.GradeResult) {
      return _i26.GradeResult.fromJson(data) as T;
    }
    if (t == _i27.GradedAnswer) {
      return _i27.GradedAnswer.fromJson(data) as T;
    }
    if (t == _i28.IntakeFlag) {
      return _i28.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i29.IntakeRejected) {
      return _i29.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i30.InventorySearch) {
      return _i30.InventorySearch.fromJson(data) as T;
    }
    if (t == _i31.Item) {
      return _i31.Item.fromJson(data) as T;
    }
    if (t == _i32.ItemAnalysis) {
      return _i32.ItemAnalysis.fromJson(data) as T;
    }
    if (t == _i33.ItemPhotos) {
      return _i33.ItemPhotos.fromJson(data) as T;
    }
    if (t == _i34.ItemPublic) {
      return _i34.ItemPublic.fromJson(data) as T;
    }
    if (t == _i35.ItemStatus) {
      return _i35.ItemStatus.fromJson(data) as T;
    }
    if (t == _i36.ItemSummary) {
      return _i36.ItemSummary.fromJson(data) as T;
    }
    if (t == _i37.ItemType) {
      return _i37.ItemType.fromJson(data) as T;
    }
    if (t == _i38.LossField) {
      return _i38.LossField.fromJson(data) as T;
    }
    if (t == _i39.LossFieldType) {
      return _i39.LossFieldType.fromJson(data) as T;
    }
    if (t == _i40.LossReport) {
      return _i40.LossReport.fromJson(data) as T;
    }
    if (t == _i41.LossReportRejected) {
      return _i41.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i42.LossReportResult) {
      return _i42.LossReportResult.fromJson(data) as T;
    }
    if (t == _i43.LossReportState) {
      return _i43.LossReportState.fromJson(data) as T;
    }
    if (t == _i44.MatchConfirmation) {
      return _i44.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i45.MatchNote) {
      return _i45.MatchNote.fromJson(data) as T;
    }
    if (t == _i46.MatchOutcome) {
      return _i46.MatchOutcome.fromJson(data) as T;
    }
    if (t == _i47.NoticeKind) {
      return _i47.NoticeKind.fromJson(data) as T;
    }
    if (t == _i48.NoticeView) {
      return _i48.NoticeView.fromJson(data) as T;
    }
    if (t == _i49.PeopleView) {
      return _i49.PeopleView.fromJson(data) as T;
    }
    if (t == _i50.PersonView) {
      return _i50.PersonView.fromJson(data) as T;
    }
    if (t == _i51.PhotoCheckRow) {
      return _i51.PhotoCheckRow.fromJson(data) as T;
    }
    if (t == _i52.PhotoCheckStatus) {
      return _i52.PhotoCheckStatus.fromJson(data) as T;
    }
    if (t == _i53.PhotoCheckView) {
      return _i53.PhotoCheckView.fromJson(data) as T;
    }
    if (t == _i54.PhotoMatch) {
      return _i54.PhotoMatch.fromJson(data) as T;
    }
    if (t == _i55.PickupView) {
      return _i55.PickupView.fromJson(data) as T;
    }
    if (t == _i56.PrivateDetail) {
      return _i56.PrivateDetail.fromJson(data) as T;
    }
    if (t == _i57.ReportMatch) {
      return _i57.ReportMatch.fromJson(data) as T;
    }
    if (t == _i58.ReportMatches) {
      return _i58.ReportMatches.fromJson(data) as T;
    }
    if (t == _i59.ReportView) {
      return _i59.ReportView.fromJson(data) as T;
    }
    if (t == _i60.RetentionReport) {
      return _i60.RetentionReport.fromJson(data) as T;
    }
    if (t == _i61.SeenDetail) {
      return _i61.SeenDetail.fromJson(data) as T;
    }
    if (t == _i62.SignUpClosed) {
      return _i62.SignUpClosed.fromJson(data) as T;
    }
    if (t == _i63.StaffDesks) {
      return _i63.StaffDesks.fromJson(data) as T;
    }
    if (t == _i64.UserProfile) {
      return _i64.UserProfile.fromJson(data) as T;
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
    if (t == _i1.getType<_i12.ClaimEnd?>()) {
      return (data != null ? _i12.ClaimEnd.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.ClaimPhotos?>()) {
      return (data != null ? _i13.ClaimPhotos.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.ClaimQueueEntry?>()) {
      return (data != null ? _i14.ClaimQueueEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.ClaimRejected?>()) {
      return (data != null ? _i15.ClaimRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.ClaimStatus?>()) {
      return (data != null ? _i16.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.ClaimView?>()) {
      return (data != null ? _i17.ClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.DeskInfo?>()) {
      return (data != null ? _i18.DeskInfo.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.DeskInviteView?>()) {
      return (data != null ? _i19.DeskInviteView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.DeskView?>()) {
      return (data != null ? _i20.DeskView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.DetailCheck?>()) {
      return (data != null ? _i21.DetailCheck.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.DetailVerdict?>()) {
      return (data != null ? _i22.DetailVerdict.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.EvidencePacket?>()) {
      return (data != null ? _i23.EvidencePacket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.GooglePlaceDetails?>()) {
      return (data != null ? _i24.GooglePlaceDetails.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.GooglePlacePrediction?>()) {
      return (data != null ? _i25.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i26.GradeResult?>()) {
      return (data != null ? _i26.GradeResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.GradedAnswer?>()) {
      return (data != null ? _i27.GradedAnswer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.IntakeFlag?>()) {
      return (data != null ? _i28.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.IntakeRejected?>()) {
      return (data != null ? _i29.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.InventorySearch?>()) {
      return (data != null ? _i30.InventorySearch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.Item?>()) {
      return (data != null ? _i31.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.ItemAnalysis?>()) {
      return (data != null ? _i32.ItemAnalysis.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.ItemPhotos?>()) {
      return (data != null ? _i33.ItemPhotos.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.ItemPublic?>()) {
      return (data != null ? _i34.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.ItemStatus?>()) {
      return (data != null ? _i35.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.ItemSummary?>()) {
      return (data != null ? _i36.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.ItemType?>()) {
      return (data != null ? _i37.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.LossField?>()) {
      return (data != null ? _i38.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.LossFieldType?>()) {
      return (data != null ? _i39.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.LossReport?>()) {
      return (data != null ? _i40.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.LossReportRejected?>()) {
      return (data != null ? _i41.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i42.LossReportResult?>()) {
      return (data != null ? _i42.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.LossReportState?>()) {
      return (data != null ? _i43.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.MatchConfirmation?>()) {
      return (data != null ? _i44.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.MatchNote?>()) {
      return (data != null ? _i45.MatchNote.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.MatchOutcome?>()) {
      return (data != null ? _i46.MatchOutcome.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i47.NoticeKind?>()) {
      return (data != null ? _i47.NoticeKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i48.NoticeView?>()) {
      return (data != null ? _i48.NoticeView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.PeopleView?>()) {
      return (data != null ? _i49.PeopleView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i50.PersonView?>()) {
      return (data != null ? _i50.PersonView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i51.PhotoCheckRow?>()) {
      return (data != null ? _i51.PhotoCheckRow.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.PhotoCheckStatus?>()) {
      return (data != null ? _i52.PhotoCheckStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.PhotoCheckView?>()) {
      return (data != null ? _i53.PhotoCheckView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.PhotoMatch?>()) {
      return (data != null ? _i54.PhotoMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i55.PickupView?>()) {
      return (data != null ? _i55.PickupView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i56.PrivateDetail?>()) {
      return (data != null ? _i56.PrivateDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i57.ReportMatch?>()) {
      return (data != null ? _i57.ReportMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i58.ReportMatches?>()) {
      return (data != null ? _i58.ReportMatches.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i59.ReportView?>()) {
      return (data != null ? _i59.ReportView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i60.RetentionReport?>()) {
      return (data != null ? _i60.RetentionReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i61.SeenDetail?>()) {
      return (data != null ? _i61.SeenDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i62.SignUpClosed?>()) {
      return (data != null ? _i62.SignUpClosed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i63.StaffDesks?>()) {
      return (data != null ? _i63.StaffDesks.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i64.UserProfile?>()) {
      return (data != null ? _i64.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<_i28.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i28.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i56.PrivateDetail>) {
      return (data as List)
              .map((e) => deserialize<_i56.PrivateDetail>(e))
              .toList()
          as T;
    }
    if (t == List<_i21.DetailCheck>) {
      return (data as List)
              .map((e) => deserialize<_i21.DetailCheck>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i27.GradedAnswer>) {
      return (data as List)
              .map((e) => deserialize<_i27.GradedAnswer>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i27.GradedAnswer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i27.GradedAnswer>(e))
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
    if (t == List<_i38.LossField>) {
      return (data as List).map((e) => deserialize<_i38.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i45.MatchNote>) {
      return (data as List).map((e) => deserialize<_i45.MatchNote>(e)).toList()
          as T;
    }
    if (t == List<_i2.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i2.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i28.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i28.IntakeFlag>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i61.SeenDetail>) {
      return (data as List).map((e) => deserialize<_i61.SeenDetail>(e)).toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_i36.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i36.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i18.DeskInfo>) {
      return (data as List).map((e) => deserialize<_i18.DeskInfo>(e)).toList()
          as T;
    }
    if (t == List<_i50.PersonView>) {
      return (data as List).map((e) => deserialize<_i50.PersonView>(e)).toList()
          as T;
    }
    if (t == List<_i51.PhotoCheckRow>) {
      return (data as List)
              .map((e) => deserialize<_i51.PhotoCheckRow>(e))
              .toList()
          as T;
    }
    if (t == List<_i57.ReportMatch>) {
      return (data as List)
              .map((e) => deserialize<_i57.ReportMatch>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.DeskView>) {
      return (data as List).map((e) => deserialize<_i20.DeskView>(e)).toList()
          as T;
    }
    if (t == List<_i65.ClaimQueueEntry>) {
      return (data as List)
              .map((e) => deserialize<_i65.ClaimQueueEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i66.ReportView>) {
      return (data as List).map((e) => deserialize<_i66.ReportView>(e)).toList()
          as T;
    }
    if (t == List<_i67.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i67.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == List<_i68.MatchNote>) {
      return (data as List).map((e) => deserialize<_i68.MatchNote>(e)).toList()
          as T;
    }
    if (t == List<_i69.AgentToken>) {
      return (data as List).map((e) => deserialize<_i69.AgentToken>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i70.ClaimView>) {
      return (data as List).map((e) => deserialize<_i70.ClaimView>(e)).toList()
          as T;
    }
    if (t == List<_i71.DeskInviteView>) {
      return (data as List)
              .map((e) => deserialize<_i71.DeskInviteView>(e))
              .toList()
          as T;
    }
    if (t == List<_i72.DeskInfo>) {
      return (data as List).map((e) => deserialize<_i72.DeskInfo>(e)).toList()
          as T;
    }
    if (t == List<_i73.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i73.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<_i74.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i74.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i75.NoticeView>) {
      return (data as List).map((e) => deserialize<_i75.NoticeView>(e)).toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i76.LossField>) {
      return (data as List).map((e) => deserialize<_i76.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i77.AgentReportView>) {
      return (data as List)
              .map((e) => deserialize<_i77.AgentReportView>(e))
              .toList()
          as T;
    }
    if (t == List<_i78.LossReport>) {
      return (data as List).map((e) => deserialize<_i78.LossReport>(e)).toList()
          as T;
    }
    if (t == List<_i79.AgentItemView>) {
      return (data as List)
              .map((e) => deserialize<_i79.AgentItemView>(e))
              .toList()
          as T;
    }
    try {
      return _i80.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i81.Protocol().deserialize<T>(data, t);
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
      _i12.ClaimEnd => 'ClaimEnd',
      _i13.ClaimPhotos => 'ClaimPhotos',
      _i14.ClaimQueueEntry => 'ClaimQueueEntry',
      _i15.ClaimRejected => 'ClaimRejected',
      _i16.ClaimStatus => 'ClaimStatus',
      _i17.ClaimView => 'ClaimView',
      _i18.DeskInfo => 'DeskInfo',
      _i19.DeskInviteView => 'DeskInviteView',
      _i20.DeskView => 'DeskView',
      _i21.DetailCheck => 'DetailCheck',
      _i22.DetailVerdict => 'DetailVerdict',
      _i23.EvidencePacket => 'EvidencePacket',
      _i24.GooglePlaceDetails => 'GooglePlaceDetails',
      _i25.GooglePlacePrediction => 'GooglePlacePrediction',
      _i26.GradeResult => 'GradeResult',
      _i27.GradedAnswer => 'GradedAnswer',
      _i28.IntakeFlag => 'IntakeFlag',
      _i29.IntakeRejected => 'IntakeRejected',
      _i30.InventorySearch => 'InventorySearch',
      _i31.Item => 'Item',
      _i32.ItemAnalysis => 'ItemAnalysis',
      _i33.ItemPhotos => 'ItemPhotos',
      _i34.ItemPublic => 'ItemPublic',
      _i35.ItemStatus => 'ItemStatus',
      _i36.ItemSummary => 'ItemSummary',
      _i37.ItemType => 'ItemType',
      _i38.LossField => 'LossField',
      _i39.LossFieldType => 'LossFieldType',
      _i40.LossReport => 'LossReport',
      _i41.LossReportRejected => 'LossReportRejected',
      _i42.LossReportResult => 'LossReportResult',
      _i43.LossReportState => 'LossReportState',
      _i44.MatchConfirmation => 'MatchConfirmation',
      _i45.MatchNote => 'MatchNote',
      _i46.MatchOutcome => 'MatchOutcome',
      _i47.NoticeKind => 'NoticeKind',
      _i48.NoticeView => 'NoticeView',
      _i49.PeopleView => 'PeopleView',
      _i50.PersonView => 'PersonView',
      _i51.PhotoCheckRow => 'PhotoCheckRow',
      _i52.PhotoCheckStatus => 'PhotoCheckStatus',
      _i53.PhotoCheckView => 'PhotoCheckView',
      _i54.PhotoMatch => 'PhotoMatch',
      _i55.PickupView => 'PickupView',
      _i56.PrivateDetail => 'PrivateDetail',
      _i57.ReportMatch => 'ReportMatch',
      _i58.ReportMatches => 'ReportMatches',
      _i59.ReportView => 'ReportView',
      _i60.RetentionReport => 'RetentionReport',
      _i61.SeenDetail => 'SeenDetail',
      _i62.SignUpClosed => 'SignUpClosed',
      _i63.StaffDesks => 'StaffDesks',
      _i64.UserProfile => 'UserProfile',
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
      case _i12.ClaimEnd():
        return 'ClaimEnd';
      case _i13.ClaimPhotos():
        return 'ClaimPhotos';
      case _i14.ClaimQueueEntry():
        return 'ClaimQueueEntry';
      case _i15.ClaimRejected():
        return 'ClaimRejected';
      case _i16.ClaimStatus():
        return 'ClaimStatus';
      case _i17.ClaimView():
        return 'ClaimView';
      case _i18.DeskInfo():
        return 'DeskInfo';
      case _i19.DeskInviteView():
        return 'DeskInviteView';
      case _i20.DeskView():
        return 'DeskView';
      case _i21.DetailCheck():
        return 'DetailCheck';
      case _i22.DetailVerdict():
        return 'DetailVerdict';
      case _i23.EvidencePacket():
        return 'EvidencePacket';
      case _i24.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i25.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i26.GradeResult():
        return 'GradeResult';
      case _i27.GradedAnswer():
        return 'GradedAnswer';
      case _i28.IntakeFlag():
        return 'IntakeFlag';
      case _i29.IntakeRejected():
        return 'IntakeRejected';
      case _i30.InventorySearch():
        return 'InventorySearch';
      case _i31.Item():
        return 'Item';
      case _i32.ItemAnalysis():
        return 'ItemAnalysis';
      case _i33.ItemPhotos():
        return 'ItemPhotos';
      case _i34.ItemPublic():
        return 'ItemPublic';
      case _i35.ItemStatus():
        return 'ItemStatus';
      case _i36.ItemSummary():
        return 'ItemSummary';
      case _i37.ItemType():
        return 'ItemType';
      case _i38.LossField():
        return 'LossField';
      case _i39.LossFieldType():
        return 'LossFieldType';
      case _i40.LossReport():
        return 'LossReport';
      case _i41.LossReportRejected():
        return 'LossReportRejected';
      case _i42.LossReportResult():
        return 'LossReportResult';
      case _i43.LossReportState():
        return 'LossReportState';
      case _i44.MatchConfirmation():
        return 'MatchConfirmation';
      case _i45.MatchNote():
        return 'MatchNote';
      case _i46.MatchOutcome():
        return 'MatchOutcome';
      case _i47.NoticeKind():
        return 'NoticeKind';
      case _i48.NoticeView():
        return 'NoticeView';
      case _i49.PeopleView():
        return 'PeopleView';
      case _i50.PersonView():
        return 'PersonView';
      case _i51.PhotoCheckRow():
        return 'PhotoCheckRow';
      case _i52.PhotoCheckStatus():
        return 'PhotoCheckStatus';
      case _i53.PhotoCheckView():
        return 'PhotoCheckView';
      case _i54.PhotoMatch():
        return 'PhotoMatch';
      case _i55.PickupView():
        return 'PickupView';
      case _i56.PrivateDetail():
        return 'PrivateDetail';
      case _i57.ReportMatch():
        return 'ReportMatch';
      case _i58.ReportMatches():
        return 'ReportMatches';
      case _i59.ReportView():
        return 'ReportView';
      case _i60.RetentionReport():
        return 'RetentionReport';
      case _i61.SeenDetail():
        return 'SeenDetail';
      case _i62.SignUpClosed():
        return 'SignUpClosed';
      case _i63.StaffDesks():
        return 'StaffDesks';
      case _i64.UserProfile():
        return 'UserProfile';
    }
    className = _i80.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i81.Protocol().getClassNameForObject(data);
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
    if (dataClassName == 'ClaimEnd') {
      return deserialize<_i12.ClaimEnd>(data['data']);
    }
    if (dataClassName == 'ClaimPhotos') {
      return deserialize<_i13.ClaimPhotos>(data['data']);
    }
    if (dataClassName == 'ClaimQueueEntry') {
      return deserialize<_i14.ClaimQueueEntry>(data['data']);
    }
    if (dataClassName == 'ClaimRejected') {
      return deserialize<_i15.ClaimRejected>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i16.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'ClaimView') {
      return deserialize<_i17.ClaimView>(data['data']);
    }
    if (dataClassName == 'DeskInfo') {
      return deserialize<_i18.DeskInfo>(data['data']);
    }
    if (dataClassName == 'DeskInviteView') {
      return deserialize<_i19.DeskInviteView>(data['data']);
    }
    if (dataClassName == 'DeskView') {
      return deserialize<_i20.DeskView>(data['data']);
    }
    if (dataClassName == 'DetailCheck') {
      return deserialize<_i21.DetailCheck>(data['data']);
    }
    if (dataClassName == 'DetailVerdict') {
      return deserialize<_i22.DetailVerdict>(data['data']);
    }
    if (dataClassName == 'EvidencePacket') {
      return deserialize<_i23.EvidencePacket>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i24.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i25.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'GradeResult') {
      return deserialize<_i26.GradeResult>(data['data']);
    }
    if (dataClassName == 'GradedAnswer') {
      return deserialize<_i27.GradedAnswer>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i28.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i29.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'InventorySearch') {
      return deserialize<_i30.InventorySearch>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i31.Item>(data['data']);
    }
    if (dataClassName == 'ItemAnalysis') {
      return deserialize<_i32.ItemAnalysis>(data['data']);
    }
    if (dataClassName == 'ItemPhotos') {
      return deserialize<_i33.ItemPhotos>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i34.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i35.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i36.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i37.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i38.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i39.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i40.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i41.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i42.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i43.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i44.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'MatchNote') {
      return deserialize<_i45.MatchNote>(data['data']);
    }
    if (dataClassName == 'MatchOutcome') {
      return deserialize<_i46.MatchOutcome>(data['data']);
    }
    if (dataClassName == 'NoticeKind') {
      return deserialize<_i47.NoticeKind>(data['data']);
    }
    if (dataClassName == 'NoticeView') {
      return deserialize<_i48.NoticeView>(data['data']);
    }
    if (dataClassName == 'PeopleView') {
      return deserialize<_i49.PeopleView>(data['data']);
    }
    if (dataClassName == 'PersonView') {
      return deserialize<_i50.PersonView>(data['data']);
    }
    if (dataClassName == 'PhotoCheckRow') {
      return deserialize<_i51.PhotoCheckRow>(data['data']);
    }
    if (dataClassName == 'PhotoCheckStatus') {
      return deserialize<_i52.PhotoCheckStatus>(data['data']);
    }
    if (dataClassName == 'PhotoCheckView') {
      return deserialize<_i53.PhotoCheckView>(data['data']);
    }
    if (dataClassName == 'PhotoMatch') {
      return deserialize<_i54.PhotoMatch>(data['data']);
    }
    if (dataClassName == 'PickupView') {
      return deserialize<_i55.PickupView>(data['data']);
    }
    if (dataClassName == 'PrivateDetail') {
      return deserialize<_i56.PrivateDetail>(data['data']);
    }
    if (dataClassName == 'ReportMatch') {
      return deserialize<_i57.ReportMatch>(data['data']);
    }
    if (dataClassName == 'ReportMatches') {
      return deserialize<_i58.ReportMatches>(data['data']);
    }
    if (dataClassName == 'ReportView') {
      return deserialize<_i59.ReportView>(data['data']);
    }
    if (dataClassName == 'RetentionReport') {
      return deserialize<_i60.RetentionReport>(data['data']);
    }
    if (dataClassName == 'SeenDetail') {
      return deserialize<_i61.SeenDetail>(data['data']);
    }
    if (dataClassName == 'SignUpClosed') {
      return deserialize<_i62.SignUpClosed>(data['data']);
    }
    if (dataClassName == 'StaffDesks') {
      return deserialize<_i63.StaffDesks>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i64.UserProfile>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i80.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i81.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
