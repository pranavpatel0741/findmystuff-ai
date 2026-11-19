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
import 'notice_kind.dart' as _i2;

abstract class NoticeView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  NoticeView._({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.itemId,
    this.claimId,
    this.reportId,
    required this.at,
    required this.read,
  });

  factory NoticeView({
    required int id,
    required _i2.NoticeKind kind,
    required String title,
    required String body,
    int? itemId,
    int? claimId,
    int? reportId,
    required DateTime at,
    required bool read,
  }) = _NoticeViewImpl;

  factory NoticeView.fromJson(Map<String, dynamic> jsonSerialization) {
    return NoticeView(
      id: jsonSerialization['id'] as int,
      kind: _i2.NoticeKind.fromJson((jsonSerialization['kind'] as String)),
      title: jsonSerialization['title'] as String,
      body: jsonSerialization['body'] as String,
      itemId: jsonSerialization['itemId'] as int?,
      claimId: jsonSerialization['claimId'] as int?,
      reportId: jsonSerialization['reportId'] as int?,
      at: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
      read: jsonSerialization['read'] as bool,
    );
  }

  int id;

  _i2.NoticeKind kind;

  String title;

  String body;

  int? itemId;

  int? claimId;

  int? reportId;

  DateTime at;

  bool read;

  /// Returns a shallow copy of this [NoticeView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  NoticeView copyWith({
    int? id,
    _i2.NoticeKind? kind,
    String? title,
    String? body,
    int? itemId,
    int? claimId,
    int? reportId,
    DateTime? at,
    bool? read,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NoticeView',
      'id': id,
      'kind': kind.toJson(),
      'title': title,
      'body': body,
      if (itemId != null) 'itemId': itemId,
      if (claimId != null) 'claimId': claimId,
      if (reportId != null) 'reportId': reportId,
      'at': at.toJson(),
      'read': read,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NoticeView',
      'id': id,
      'kind': kind.toJson(),
      'title': title,
      'body': body,
      if (itemId != null) 'itemId': itemId,
      if (claimId != null) 'claimId': claimId,
      if (reportId != null) 'reportId': reportId,
      'at': at.toJson(),
      'read': read,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NoticeViewImpl extends NoticeView {
  _NoticeViewImpl({
    required int id,
    required _i2.NoticeKind kind,
    required String title,
    required String body,
    int? itemId,
    int? claimId,
    int? reportId,
    required DateTime at,
    required bool read,
  }) : super._(
         id: id,
         kind: kind,
         title: title,
         body: body,
         itemId: itemId,
         claimId: claimId,
         reportId: reportId,
         at: at,
         read: read,
       );

  /// Returns a shallow copy of this [NoticeView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  NoticeView copyWith({
    int? id,
    _i2.NoticeKind? kind,
    String? title,
    String? body,
    Object? itemId = _Undefined,
    Object? claimId = _Undefined,
    Object? reportId = _Undefined,
    DateTime? at,
    bool? read,
  }) {
    return NoticeView(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      itemId: itemId is int? ? itemId : this.itemId,
      claimId: claimId is int? ? claimId : this.claimId,
      reportId: reportId is int? ? reportId : this.reportId,
      at: at ?? this.at,
      read: read ?? this.read,
    );
  }
}
