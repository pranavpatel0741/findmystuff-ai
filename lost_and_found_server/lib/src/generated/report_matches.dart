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
import 'report_view.dart' as _i2;
import 'report_match.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class ReportMatches
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ReportMatches._({
    required this.report,
    required this.items,
  });

  factory ReportMatches({
    required _i2.ReportView report,
    required List<_i3.ReportMatch> items,
  }) = _ReportMatchesImpl;

  factory ReportMatches.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReportMatches(
      report: _i4.Protocol().deserialize<_i2.ReportView>(
        jsonSerialization['report'],
      ),
      items: _i4.Protocol().deserialize<List<_i3.ReportMatch>>(
        jsonSerialization['items'],
      ),
    );
  }

  _i2.ReportView report;

  List<_i3.ReportMatch> items;

  /// Returns a shallow copy of this [ReportMatches]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ReportMatches copyWith({
    _i2.ReportView? report,
    List<_i3.ReportMatch>? items,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReportMatches',
      'report': report.toJson(),
      'items': items.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReportMatches',
      'report': report.toJsonForProtocol(),
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ReportMatchesImpl extends ReportMatches {
  _ReportMatchesImpl({
    required _i2.ReportView report,
    required List<_i3.ReportMatch> items,
  }) : super._(
         report: report,
         items: items,
       );

  /// Returns a shallow copy of this [ReportMatches]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ReportMatches copyWith({
    _i2.ReportView? report,
    List<_i3.ReportMatch>? items,
  }) {
    return ReportMatches(
      report: report ?? this.report.copyWith(),
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
    );
  }
}
