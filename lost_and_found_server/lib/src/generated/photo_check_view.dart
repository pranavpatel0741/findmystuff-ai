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
import 'photo_check_status.dart' as _i2;
import 'photo_check_row.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class PhotoCheckView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PhotoCheckView._({
    required this.status,
    required this.addedAt,
    this.takenAt,
    required this.takenNote,
    required this.rows,
    required this.purged,
  });

  factory PhotoCheckView({
    required _i2.PhotoCheckStatus status,
    required DateTime addedAt,
    DateTime? takenAt,
    required String takenNote,
    required List<_i3.PhotoCheckRow> rows,
    required bool purged,
  }) = _PhotoCheckViewImpl;

  factory PhotoCheckView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PhotoCheckView(
      status: _i2.PhotoCheckStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
      takenAt: jsonSerialization['takenAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['takenAt']),
      takenNote: jsonSerialization['takenNote'] as String,
      rows: _i4.Protocol().deserialize<List<_i3.PhotoCheckRow>>(
        jsonSerialization['rows'],
      ),
      purged: jsonSerialization['purged'] as bool,
    );
  }

  _i2.PhotoCheckStatus status;

  DateTime addedAt;

  DateTime? takenAt;

  String takenNote;

  List<_i3.PhotoCheckRow> rows;

  bool purged;

  /// Returns a shallow copy of this [PhotoCheckView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PhotoCheckView copyWith({
    _i2.PhotoCheckStatus? status,
    DateTime? addedAt,
    DateTime? takenAt,
    String? takenNote,
    List<_i3.PhotoCheckRow>? rows,
    bool? purged,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PhotoCheckView',
      'status': status.toJson(),
      'addedAt': addedAt.toJson(),
      if (takenAt != null) 'takenAt': takenAt?.toJson(),
      'takenNote': takenNote,
      'rows': rows.toJson(valueToJson: (v) => v.toJson()),
      'purged': purged,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PhotoCheckView',
      'status': status.toJson(),
      'addedAt': addedAt.toJson(),
      if (takenAt != null) 'takenAt': takenAt?.toJson(),
      'takenNote': takenNote,
      'rows': rows.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'purged': purged,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PhotoCheckViewImpl extends PhotoCheckView {
  _PhotoCheckViewImpl({
    required _i2.PhotoCheckStatus status,
    required DateTime addedAt,
    DateTime? takenAt,
    required String takenNote,
    required List<_i3.PhotoCheckRow> rows,
    required bool purged,
  }) : super._(
         status: status,
         addedAt: addedAt,
         takenAt: takenAt,
         takenNote: takenNote,
         rows: rows,
         purged: purged,
       );

  /// Returns a shallow copy of this [PhotoCheckView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PhotoCheckView copyWith({
    _i2.PhotoCheckStatus? status,
    DateTime? addedAt,
    Object? takenAt = _Undefined,
    String? takenNote,
    List<_i3.PhotoCheckRow>? rows,
    bool? purged,
  }) {
    return PhotoCheckView(
      status: status ?? this.status,
      addedAt: addedAt ?? this.addedAt,
      takenAt: takenAt is DateTime? ? takenAt : this.takenAt,
      takenNote: takenNote ?? this.takenNote,
      rows: rows ?? this.rows.map((e0) => e0.copyWith()).toList(),
      purged: purged ?? this.purged,
    );
  }
}
