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
import 'agent_kind.dart' as _i2;

abstract class AgentToken
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AgentToken._({
    required this.id,
    required this.kind,
    required this.label,
    required this.created,
    required this.lastUsed,
    this.expiresAt,
  });

  factory AgentToken({
    required _i1.UuidValue id,
    required _i2.AgentKind kind,
    required String label,
    required DateTime created,
    required DateTime lastUsed,
    DateTime? expiresAt,
  }) = _AgentTokenImpl;

  factory AgentToken.fromJson(Map<String, dynamic> jsonSerialization) {
    return AgentToken(
      id: _i1.UuidValueJsonExtension.fromJson(jsonSerialization['id']),
      kind: _i2.AgentKind.fromJson((jsonSerialization['kind'] as String)),
      label: jsonSerialization['label'] as String,
      created: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['created']),
      lastUsed: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastUsed'],
      ),
      expiresAt: jsonSerialization['expiresAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
    );
  }

  _i1.UuidValue id;

  _i2.AgentKind kind;

  String label;

  DateTime created;

  DateTime lastUsed;

  DateTime? expiresAt;

  /// Returns a shallow copy of this [AgentToken]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AgentToken copyWith({
    _i1.UuidValue? id,
    _i2.AgentKind? kind,
    String? label,
    DateTime? created,
    DateTime? lastUsed,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AgentToken',
      'id': id.toJson(),
      'kind': kind.toJson(),
      'label': label,
      'created': created.toJson(),
      'lastUsed': lastUsed.toJson(),
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AgentToken',
      'id': id.toJson(),
      'kind': kind.toJson(),
      'label': label,
      'created': created.toJson(),
      'lastUsed': lastUsed.toJson(),
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AgentTokenImpl extends AgentToken {
  _AgentTokenImpl({
    required _i1.UuidValue id,
    required _i2.AgentKind kind,
    required String label,
    required DateTime created,
    required DateTime lastUsed,
    DateTime? expiresAt,
  }) : super._(
         id: id,
         kind: kind,
         label: label,
         created: created,
         lastUsed: lastUsed,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [AgentToken]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AgentToken copyWith({
    _i1.UuidValue? id,
    _i2.AgentKind? kind,
    String? label,
    DateTime? created,
    DateTime? lastUsed,
    Object? expiresAt = _Undefined,
  }) {
    return AgentToken(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      created: created ?? this.created,
      lastUsed: lastUsed ?? this.lastUsed,
      expiresAt: expiresAt is DateTime? ? expiresAt : this.expiresAt,
    );
  }
}
