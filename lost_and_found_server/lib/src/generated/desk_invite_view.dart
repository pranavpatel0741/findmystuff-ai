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
import 'desk_info.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class DeskInviteView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  DeskInviteView._({
    required this.reportId,
    required this.item,
    required this.desk,
    required this.invitedAt,
  });

  factory DeskInviteView({
    required int reportId,
    required _i2.ItemSummary item,
    required _i3.DeskInfo desk,
    required DateTime invitedAt,
  }) = _DeskInviteViewImpl;

  factory DeskInviteView.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeskInviteView(
      reportId: jsonSerialization['reportId'] as int,
      item: _i4.Protocol().deserialize<_i2.ItemSummary>(
        jsonSerialization['item'],
      ),
      desk: _i4.Protocol().deserialize<_i3.DeskInfo>(jsonSerialization['desk']),
      invitedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['invitedAt'],
      ),
    );
  }

  int reportId;

  _i2.ItemSummary item;

  _i3.DeskInfo desk;

  DateTime invitedAt;

  /// Returns a shallow copy of this [DeskInviteView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  DeskInviteView copyWith({
    int? reportId,
    _i2.ItemSummary? item,
    _i3.DeskInfo? desk,
    DateTime? invitedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeskInviteView',
      'reportId': reportId,
      'item': item.toJson(),
      'desk': desk.toJson(),
      'invitedAt': invitedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeskInviteView',
      'reportId': reportId,
      'item': item.toJsonForProtocol(),
      'desk': desk.toJsonForProtocol(),
      'invitedAt': invitedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _DeskInviteViewImpl extends DeskInviteView {
  _DeskInviteViewImpl({
    required int reportId,
    required _i2.ItemSummary item,
    required _i3.DeskInfo desk,
    required DateTime invitedAt,
  }) : super._(
         reportId: reportId,
         item: item,
         desk: desk,
         invitedAt: invitedAt,
       );

  /// Returns a shallow copy of this [DeskInviteView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  DeskInviteView copyWith({
    int? reportId,
    _i2.ItemSummary? item,
    _i3.DeskInfo? desk,
    DateTime? invitedAt,
  }) {
    return DeskInviteView(
      reportId: reportId ?? this.reportId,
      item: item ?? this.item.copyWith(),
      desk: desk ?? this.desk.copyWith(),
      invitedAt: invitedAt ?? this.invitedAt,
    );
  }
}
