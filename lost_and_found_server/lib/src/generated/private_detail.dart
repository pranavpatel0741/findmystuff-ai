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

abstract class PrivateDetail
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PrivateDetail._({
    required this.id,
    required this.kind,
    required this.question,
    required this.detail,
    required this.addedBy,
    required this.addedAt,
  });

  factory PrivateDetail({
    required int id,
    required String kind,
    required String question,
    required String detail,
    required String addedBy,
    required DateTime addedAt,
  }) = _PrivateDetailImpl;

  factory PrivateDetail.fromJson(Map<String, dynamic> jsonSerialization) {
    return PrivateDetail(
      id: jsonSerialization['id'] as int,
      kind: jsonSerialization['kind'] as String,
      question: jsonSerialization['question'] as String,
      detail: jsonSerialization['detail'] as String,
      addedBy: jsonSerialization['addedBy'] as String,
      addedAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['addedAt']),
    );
  }

  int id;

  String kind;

  String question;

  String detail;

  String addedBy;

  DateTime addedAt;

  /// Returns a shallow copy of this [PrivateDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PrivateDetail copyWith({
    int? id,
    String? kind,
    String? question,
    String? detail,
    String? addedBy,
    DateTime? addedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PrivateDetail',
      'id': id,
      'kind': kind,
      'question': question,
      'detail': detail,
      'addedBy': addedBy,
      'addedAt': addedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PrivateDetail',
      'id': id,
      'kind': kind,
      'question': question,
      'detail': detail,
      'addedBy': addedBy,
      'addedAt': addedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _PrivateDetailImpl extends PrivateDetail {
  _PrivateDetailImpl({
    required int id,
    required String kind,
    required String question,
    required String detail,
    required String addedBy,
    required DateTime addedAt,
  }) : super._(
         id: id,
         kind: kind,
         question: question,
         detail: detail,
         addedBy: addedBy,
         addedAt: addedAt,
       );

  /// Returns a shallow copy of this [PrivateDetail]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PrivateDetail copyWith({
    int? id,
    String? kind,
    String? question,
    String? detail,
    String? addedBy,
    DateTime? addedAt,
  }) {
    return PrivateDetail(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      question: question ?? this.question,
      detail: detail ?? this.detail,
      addedBy: addedBy ?? this.addedBy,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
