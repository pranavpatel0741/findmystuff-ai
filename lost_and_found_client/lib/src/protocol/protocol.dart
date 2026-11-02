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
import 'challenge_view.dart' as _i4;
import 'claim_queue_entry.dart' as _i5;
import 'claim_rejected.dart' as _i6;
import 'claim_status.dart' as _i7;
import 'claim_view.dart' as _i8;
import 'evidence_packet.dart' as _i9;
import 'google_place_details.dart' as _i10;
import 'google_place_prediction.dart' as _i11;
import 'grade_result.dart' as _i12;
import 'graded_answer.dart' as _i13;
import 'intake_flag.dart' as _i14;
import 'intake_rejected.dart' as _i15;
import 'item.dart' as _i16;
import 'item_public.dart' as _i17;
import 'item_status.dart' as _i18;
import 'item_summary.dart' as _i19;
import 'item_type.dart' as _i20;
import 'loss_field.dart' as _i21;
import 'loss_field_type.dart' as _i22;
import 'loss_report.dart' as _i23;
import 'loss_report_rejected.dart' as _i24;
import 'loss_report_result.dart' as _i25;
import 'loss_report_state.dart' as _i26;
import 'match_confirmation.dart' as _i27;
import 'retention_report.dart' as _i28;
import 'user_profile.dart' as _i29;
import 'package:lost_and_found_client/src/protocol/claim_queue_entry.dart'
    as _i30;
import 'package:lost_and_found_client/src/protocol/admin_item_view.dart'
    as _i31;
import 'package:lost_and_found_client/src/protocol/claim_view.dart' as _i32;
import 'package:lost_and_found_client/src/protocol/google_place_prediction.dart'
    as _i33;
import 'package:lost_and_found_client/src/protocol/intake_flag.dart' as _i34;
import 'package:lost_and_found_client/src/protocol/item.dart' as _i35;
import 'package:lost_and_found_client/src/protocol/loss_field.dart' as _i36;
import 'package:lost_and_found_client/src/protocol/loss_report.dart' as _i37;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i38;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i39;
export 'admin_item_view.dart';
export 'admin_overview.dart';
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
    if (t == _i4.ChallengeView) {
      return _i4.ChallengeView.fromJson(data) as T;
    }
    if (t == _i5.ClaimQueueEntry) {
      return _i5.ClaimQueueEntry.fromJson(data) as T;
    }
    if (t == _i6.ClaimRejected) {
      return _i6.ClaimRejected.fromJson(data) as T;
    }
    if (t == _i7.ClaimStatus) {
      return _i7.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i8.ClaimView) {
      return _i8.ClaimView.fromJson(data) as T;
    }
    if (t == _i9.EvidencePacket) {
      return _i9.EvidencePacket.fromJson(data) as T;
    }
    if (t == _i10.GooglePlaceDetails) {
      return _i10.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i11.GooglePlacePrediction) {
      return _i11.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i12.GradeResult) {
      return _i12.GradeResult.fromJson(data) as T;
    }
    if (t == _i13.GradedAnswer) {
      return _i13.GradedAnswer.fromJson(data) as T;
    }
    if (t == _i14.IntakeFlag) {
      return _i14.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i15.IntakeRejected) {
      return _i15.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i16.Item) {
      return _i16.Item.fromJson(data) as T;
    }
    if (t == _i17.ItemPublic) {
      return _i17.ItemPublic.fromJson(data) as T;
    }
    if (t == _i18.ItemStatus) {
      return _i18.ItemStatus.fromJson(data) as T;
    }
    if (t == _i19.ItemSummary) {
      return _i19.ItemSummary.fromJson(data) as T;
    }
    if (t == _i20.ItemType) {
      return _i20.ItemType.fromJson(data) as T;
    }
    if (t == _i21.LossField) {
      return _i21.LossField.fromJson(data) as T;
    }
    if (t == _i22.LossFieldType) {
      return _i22.LossFieldType.fromJson(data) as T;
    }
    if (t == _i23.LossReport) {
      return _i23.LossReport.fromJson(data) as T;
    }
    if (t == _i24.LossReportRejected) {
      return _i24.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i25.LossReportResult) {
      return _i25.LossReportResult.fromJson(data) as T;
    }
    if (t == _i26.LossReportState) {
      return _i26.LossReportState.fromJson(data) as T;
    }
    if (t == _i27.MatchConfirmation) {
      return _i27.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i28.RetentionReport) {
      return _i28.RetentionReport.fromJson(data) as T;
    }
    if (t == _i29.UserProfile) {
      return _i29.UserProfile.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AdminItemView?>()) {
      return (data != null ? _i2.AdminItemView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.AdminOverview?>()) {
      return (data != null ? _i3.AdminOverview.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.ChallengeView?>()) {
      return (data != null ? _i4.ChallengeView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.ClaimQueueEntry?>()) {
      return (data != null ? _i5.ClaimQueueEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.ClaimRejected?>()) {
      return (data != null ? _i6.ClaimRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.ClaimStatus?>()) {
      return (data != null ? _i7.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.ClaimView?>()) {
      return (data != null ? _i8.ClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.EvidencePacket?>()) {
      return (data != null ? _i9.EvidencePacket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.GooglePlaceDetails?>()) {
      return (data != null ? _i10.GooglePlaceDetails.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i11.GooglePlacePrediction?>()) {
      return (data != null ? _i11.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i12.GradeResult?>()) {
      return (data != null ? _i12.GradeResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.GradedAnswer?>()) {
      return (data != null ? _i13.GradedAnswer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.IntakeFlag?>()) {
      return (data != null ? _i14.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.IntakeRejected?>()) {
      return (data != null ? _i15.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.Item?>()) {
      return (data != null ? _i16.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.ItemPublic?>()) {
      return (data != null ? _i17.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.ItemStatus?>()) {
      return (data != null ? _i18.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.ItemSummary?>()) {
      return (data != null ? _i19.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.ItemType?>()) {
      return (data != null ? _i20.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.LossField?>()) {
      return (data != null ? _i21.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.LossFieldType?>()) {
      return (data != null ? _i22.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.LossReport?>()) {
      return (data != null ? _i23.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.LossReportRejected?>()) {
      return (data != null ? _i24.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.LossReportResult?>()) {
      return (data != null ? _i25.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.LossReportState?>()) {
      return (data != null ? _i26.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.MatchConfirmation?>()) {
      return (data != null ? _i27.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.RetentionReport?>()) {
      return (data != null ? _i28.RetentionReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.UserProfile?>()) {
      return (data != null ? _i29.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<_i14.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i14.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i13.GradedAnswer>) {
      return (data as List)
              .map((e) => deserialize<_i13.GradedAnswer>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == _i1.getType<List<_i14.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i14.IntakeFlag>(e))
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
    if (t == List<_i21.LossField>) {
      return (data as List).map((e) => deserialize<_i21.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i19.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i19.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i30.ClaimQueueEntry>) {
      return (data as List)
              .map((e) => deserialize<_i30.ClaimQueueEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i31.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i31.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i32.ClaimView>) {
      return (data as List).map((e) => deserialize<_i32.ClaimView>(e)).toList()
          as T;
    }
    if (t == List<_i33.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i33.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<_i34.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i34.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i35.Item>) {
      return (data as List).map((e) => deserialize<_i35.Item>(e)).toList() as T;
    }
    if (t == List<_i36.LossField>) {
      return (data as List).map((e) => deserialize<_i36.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i37.LossReport>) {
      return (data as List).map((e) => deserialize<_i37.LossReport>(e)).toList()
          as T;
    }
    try {
      return _i38.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i39.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AdminItemView => 'AdminItemView',
      _i3.AdminOverview => 'AdminOverview',
      _i4.ChallengeView => 'ChallengeView',
      _i5.ClaimQueueEntry => 'ClaimQueueEntry',
      _i6.ClaimRejected => 'ClaimRejected',
      _i7.ClaimStatus => 'ClaimStatus',
      _i8.ClaimView => 'ClaimView',
      _i9.EvidencePacket => 'EvidencePacket',
      _i10.GooglePlaceDetails => 'GooglePlaceDetails',
      _i11.GooglePlacePrediction => 'GooglePlacePrediction',
      _i12.GradeResult => 'GradeResult',
      _i13.GradedAnswer => 'GradedAnswer',
      _i14.IntakeFlag => 'IntakeFlag',
      _i15.IntakeRejected => 'IntakeRejected',
      _i16.Item => 'Item',
      _i17.ItemPublic => 'ItemPublic',
      _i18.ItemStatus => 'ItemStatus',
      _i19.ItemSummary => 'ItemSummary',
      _i20.ItemType => 'ItemType',
      _i21.LossField => 'LossField',
      _i22.LossFieldType => 'LossFieldType',
      _i23.LossReport => 'LossReport',
      _i24.LossReportRejected => 'LossReportRejected',
      _i25.LossReportResult => 'LossReportResult',
      _i26.LossReportState => 'LossReportState',
      _i27.MatchConfirmation => 'MatchConfirmation',
      _i28.RetentionReport => 'RetentionReport',
      _i29.UserProfile => 'UserProfile',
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
      case _i4.ChallengeView():
        return 'ChallengeView';
      case _i5.ClaimQueueEntry():
        return 'ClaimQueueEntry';
      case _i6.ClaimRejected():
        return 'ClaimRejected';
      case _i7.ClaimStatus():
        return 'ClaimStatus';
      case _i8.ClaimView():
        return 'ClaimView';
      case _i9.EvidencePacket():
        return 'EvidencePacket';
      case _i10.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i11.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i12.GradeResult():
        return 'GradeResult';
      case _i13.GradedAnswer():
        return 'GradedAnswer';
      case _i14.IntakeFlag():
        return 'IntakeFlag';
      case _i15.IntakeRejected():
        return 'IntakeRejected';
      case _i16.Item():
        return 'Item';
      case _i17.ItemPublic():
        return 'ItemPublic';
      case _i18.ItemStatus():
        return 'ItemStatus';
      case _i19.ItemSummary():
        return 'ItemSummary';
      case _i20.ItemType():
        return 'ItemType';
      case _i21.LossField():
        return 'LossField';
      case _i22.LossFieldType():
        return 'LossFieldType';
      case _i23.LossReport():
        return 'LossReport';
      case _i24.LossReportRejected():
        return 'LossReportRejected';
      case _i25.LossReportResult():
        return 'LossReportResult';
      case _i26.LossReportState():
        return 'LossReportState';
      case _i27.MatchConfirmation():
        return 'MatchConfirmation';
      case _i28.RetentionReport():
        return 'RetentionReport';
      case _i29.UserProfile():
        return 'UserProfile';
    }
    className = _i38.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i39.Protocol().getClassNameForObject(data);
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
    if (dataClassName == 'ChallengeView') {
      return deserialize<_i4.ChallengeView>(data['data']);
    }
    if (dataClassName == 'ClaimQueueEntry') {
      return deserialize<_i5.ClaimQueueEntry>(data['data']);
    }
    if (dataClassName == 'ClaimRejected') {
      return deserialize<_i6.ClaimRejected>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i7.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'ClaimView') {
      return deserialize<_i8.ClaimView>(data['data']);
    }
    if (dataClassName == 'EvidencePacket') {
      return deserialize<_i9.EvidencePacket>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i10.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i11.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'GradeResult') {
      return deserialize<_i12.GradeResult>(data['data']);
    }
    if (dataClassName == 'GradedAnswer') {
      return deserialize<_i13.GradedAnswer>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i14.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i15.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i16.Item>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i17.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i18.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i19.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i20.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i21.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i22.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i23.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i24.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i25.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i26.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i27.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'RetentionReport') {
      return deserialize<_i28.RetentionReport>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i29.UserProfile>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i38.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i39.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
