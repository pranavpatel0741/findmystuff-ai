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
import 'item_summary.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class LossReportResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LossReportResult._({
    required this.reportId,
    required this.items,
    this.yourClaims,
  });

  factory LossReportResult({
    required int reportId,
    required List<_i2.ItemSummary> items,
    List<int>? yourClaims,
  }) = _LossReportResultImpl;

  factory LossReportResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return LossReportResult(
      reportId: jsonSerialization['reportId'] as int,
      items: _i3.Protocol().deserialize<List<_i2.ItemSummary>>(
        jsonSerialization['items'],
      ),
      yourClaims: jsonSerialization['yourClaims'] == null
          ? null
          : _i3.Protocol().deserialize<List<int>>(
              jsonSerialization['yourClaims'],
            ),
    );
  }

  int reportId;

  List<_i2.ItemSummary> items;

  List<int>? yourClaims;

  /// Returns a shallow copy of this [LossReportResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LossReportResult copyWith({
    int? reportId,
    List<_i2.ItemSummary>? items,
    List<int>? yourClaims,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LossReportResult',
      'reportId': reportId,
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      if (yourClaims != null) 'yourClaims': yourClaims?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LossReportResult',
      'reportId': reportId,
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (yourClaims != null) 'yourClaims': yourClaims?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LossReportResultImpl extends LossReportResult {
  _LossReportResultImpl({
    required int reportId,
    required List<_i2.ItemSummary> items,
    List<int>? yourClaims,
  }) : super._(
         reportId: reportId,
         items: items,
         yourClaims: yourClaims,
       );

  /// Returns a shallow copy of this [LossReportResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LossReportResult copyWith({
    int? reportId,
    List<_i2.ItemSummary>? items,
    Object? yourClaims = _Undefined,
  }) {
    return LossReportResult(
      reportId: reportId ?? this.reportId,
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      yourClaims: yourClaims is List<int>?
          ? yourClaims
          : this.yourClaims?.map((e0) => e0).toList(),
    );
  }
}
