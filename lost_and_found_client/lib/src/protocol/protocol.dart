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
import 'claim.dart' as _i2;
import 'claim_status.dart' as _i3;
import 'google_place_details.dart' as _i4;
import 'google_place_prediction.dart' as _i5;
import 'intake_flag.dart' as _i6;
import 'intake_rejected.dart' as _i7;
import 'item.dart' as _i8;
import 'item_public.dart' as _i9;
import 'item_status.dart' as _i10;
import 'item_summary.dart' as _i11;
import 'item_type.dart' as _i12;
import 'loss_field.dart' as _i13;
import 'loss_field_type.dart' as _i14;
import 'loss_report.dart' as _i15;
import 'loss_report_rejected.dart' as _i16;
import 'loss_report_result.dart' as _i17;
import 'loss_report_state.dart' as _i18;
import 'match_confirmation.dart' as _i19;
import 'user_profile.dart' as _i20;
import 'package:lost_and_found_client/src/protocol/google_place_prediction.dart'
    as _i21;
import 'package:lost_and_found_client/src/protocol/intake_flag.dart' as _i22;
import 'package:lost_and_found_client/src/protocol/item.dart' as _i23;
import 'package:lost_and_found_client/src/protocol/loss_field.dart' as _i24;
import 'package:lost_and_found_client/src/protocol/loss_report.dart' as _i25;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i26;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i27;
export 'claim.dart';
export 'claim_status.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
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

    if (t == _i2.Claim) {
      return _i2.Claim.fromJson(data) as T;
    }
    if (t == _i3.ClaimStatus) {
      return _i3.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i4.GooglePlaceDetails) {
      return _i4.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i5.GooglePlacePrediction) {
      return _i5.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i6.IntakeFlag) {
      return _i6.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i7.IntakeRejected) {
      return _i7.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i8.Item) {
      return _i8.Item.fromJson(data) as T;
    }
    if (t == _i9.ItemPublic) {
      return _i9.ItemPublic.fromJson(data) as T;
    }
    if (t == _i10.ItemStatus) {
      return _i10.ItemStatus.fromJson(data) as T;
    }
    if (t == _i11.ItemSummary) {
      return _i11.ItemSummary.fromJson(data) as T;
    }
    if (t == _i12.ItemType) {
      return _i12.ItemType.fromJson(data) as T;
    }
    if (t == _i13.LossField) {
      return _i13.LossField.fromJson(data) as T;
    }
    if (t == _i14.LossFieldType) {
      return _i14.LossFieldType.fromJson(data) as T;
    }
    if (t == _i15.LossReport) {
      return _i15.LossReport.fromJson(data) as T;
    }
    if (t == _i16.LossReportRejected) {
      return _i16.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i17.LossReportResult) {
      return _i17.LossReportResult.fromJson(data) as T;
    }
    if (t == _i18.LossReportState) {
      return _i18.LossReportState.fromJson(data) as T;
    }
    if (t == _i19.MatchConfirmation) {
      return _i19.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i20.UserProfile) {
      return _i20.UserProfile.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.Claim?>()) {
      return (data != null ? _i2.Claim.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.ClaimStatus?>()) {
      return (data != null ? _i3.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.GooglePlaceDetails?>()) {
      return (data != null ? _i4.GooglePlaceDetails.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.GooglePlacePrediction?>()) {
      return (data != null ? _i5.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i6.IntakeFlag?>()) {
      return (data != null ? _i6.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.IntakeRejected?>()) {
      return (data != null ? _i7.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.Item?>()) {
      return (data != null ? _i8.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.ItemPublic?>()) {
      return (data != null ? _i9.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.ItemStatus?>()) {
      return (data != null ? _i10.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.ItemSummary?>()) {
      return (data != null ? _i11.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.ItemType?>()) {
      return (data != null ? _i12.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.LossField?>()) {
      return (data != null ? _i13.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.LossFieldType?>()) {
      return (data != null ? _i14.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.LossReport?>()) {
      return (data != null ? _i15.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.LossReportRejected?>()) {
      return (data != null ? _i16.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.LossReportResult?>()) {
      return (data != null ? _i17.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.LossReportState?>()) {
      return (data != null ? _i18.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.MatchConfirmation?>()) {
      return (data != null ? _i19.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.UserProfile?>()) {
      return (data != null ? _i20.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i6.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i6.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i6.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i6.IntakeFlag>(e))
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
    if (t == List<_i13.LossField>) {
      return (data as List).map((e) => deserialize<_i13.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i11.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i11.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i21.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i21.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i22.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i22.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i23.Item>) {
      return (data as List).map((e) => deserialize<_i23.Item>(e)).toList() as T;
    }
    if (t == List<_i24.LossField>) {
      return (data as List).map((e) => deserialize<_i24.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i25.LossReport>) {
      return (data as List).map((e) => deserialize<_i25.LossReport>(e)).toList()
          as T;
    }
    try {
      return _i26.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i27.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.Claim => 'Claim',
      _i3.ClaimStatus => 'ClaimStatus',
      _i4.GooglePlaceDetails => 'GooglePlaceDetails',
      _i5.GooglePlacePrediction => 'GooglePlacePrediction',
      _i6.IntakeFlag => 'IntakeFlag',
      _i7.IntakeRejected => 'IntakeRejected',
      _i8.Item => 'Item',
      _i9.ItemPublic => 'ItemPublic',
      _i10.ItemStatus => 'ItemStatus',
      _i11.ItemSummary => 'ItemSummary',
      _i12.ItemType => 'ItemType',
      _i13.LossField => 'LossField',
      _i14.LossFieldType => 'LossFieldType',
      _i15.LossReport => 'LossReport',
      _i16.LossReportRejected => 'LossReportRejected',
      _i17.LossReportResult => 'LossReportResult',
      _i18.LossReportState => 'LossReportState',
      _i19.MatchConfirmation => 'MatchConfirmation',
      _i20.UserProfile => 'UserProfile',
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
      case _i2.Claim():
        return 'Claim';
      case _i3.ClaimStatus():
        return 'ClaimStatus';
      case _i4.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i5.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i6.IntakeFlag():
        return 'IntakeFlag';
      case _i7.IntakeRejected():
        return 'IntakeRejected';
      case _i8.Item():
        return 'Item';
      case _i9.ItemPublic():
        return 'ItemPublic';
      case _i10.ItemStatus():
        return 'ItemStatus';
      case _i11.ItemSummary():
        return 'ItemSummary';
      case _i12.ItemType():
        return 'ItemType';
      case _i13.LossField():
        return 'LossField';
      case _i14.LossFieldType():
        return 'LossFieldType';
      case _i15.LossReport():
        return 'LossReport';
      case _i16.LossReportRejected():
        return 'LossReportRejected';
      case _i17.LossReportResult():
        return 'LossReportResult';
      case _i18.LossReportState():
        return 'LossReportState';
      case _i19.MatchConfirmation():
        return 'MatchConfirmation';
      case _i20.UserProfile():
        return 'UserProfile';
    }
    className = _i26.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i27.Protocol().getClassNameForObject(data);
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
    if (dataClassName == 'Claim') {
      return deserialize<_i2.Claim>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i3.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i4.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i5.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i6.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i7.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i8.Item>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i9.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i10.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i11.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i12.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i13.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i14.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i15.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i16.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i17.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i18.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i19.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i20.UserProfile>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i26.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i27.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
