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

abstract class RetentionReport
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  RetentionReport._({
    required this.itemsPurged,
    required this.reportsPurged,
    required this.pickupReminders,
  });

  factory RetentionReport({
    required int itemsPurged,
    required int reportsPurged,
    required int pickupReminders,
  }) = _RetentionReportImpl;

  factory RetentionReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return RetentionReport(
      itemsPurged: jsonSerialization['itemsPurged'] as int,
      reportsPurged: jsonSerialization['reportsPurged'] as int,
      pickupReminders: jsonSerialization['pickupReminders'] as int,
    );
  }

  int itemsPurged;

  int reportsPurged;

  int pickupReminders;

  /// Returns a shallow copy of this [RetentionReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  RetentionReport copyWith({
    int? itemsPurged,
    int? reportsPurged,
    int? pickupReminders,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RetentionReport',
      'itemsPurged': itemsPurged,
      'reportsPurged': reportsPurged,
      'pickupReminders': pickupReminders,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RetentionReport',
      'itemsPurged': itemsPurged,
      'reportsPurged': reportsPurged,
      'pickupReminders': pickupReminders,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _RetentionReportImpl extends RetentionReport {
  _RetentionReportImpl({
    required int itemsPurged,
    required int reportsPurged,
    required int pickupReminders,
  }) : super._(
         itemsPurged: itemsPurged,
         reportsPurged: reportsPurged,
         pickupReminders: pickupReminders,
       );

  /// Returns a shallow copy of this [RetentionReport]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  RetentionReport copyWith({
    int? itemsPurged,
    int? reportsPurged,
    int? pickupReminders,
  }) {
    return RetentionReport(
      itemsPurged: itemsPurged ?? this.itemsPurged,
      reportsPurged: reportsPurged ?? this.reportsPurged,
      pickupReminders: pickupReminders ?? this.pickupReminders,
    );
  }
}
