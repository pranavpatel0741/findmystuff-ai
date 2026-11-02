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
import 'agent_token.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class AgentTokenCreated
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AgentTokenCreated._({
    required this.token,
    required this.info,
  });

  factory AgentTokenCreated({
    required String token,
    required _i2.AgentToken info,
  }) = _AgentTokenCreatedImpl;

  factory AgentTokenCreated.fromJson(Map<String, dynamic> jsonSerialization) {
    return AgentTokenCreated(
      token: jsonSerialization['token'] as String,
      info: _i3.Protocol().deserialize<_i2.AgentToken>(
        jsonSerialization['info'],
      ),
    );
  }

  String token;

  _i2.AgentToken info;

  /// Returns a shallow copy of this [AgentTokenCreated]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AgentTokenCreated copyWith({
    String? token,
    _i2.AgentToken? info,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AgentTokenCreated',
      'token': token,
      'info': info.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AgentTokenCreated',
      'token': token,
      'info': info.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AgentTokenCreatedImpl extends AgentTokenCreated {
  _AgentTokenCreatedImpl({
    required String token,
    required _i2.AgentToken info,
  }) : super._(
         token: token,
         info: info,
       );

  /// Returns a shallow copy of this [AgentTokenCreated]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AgentTokenCreated copyWith({
    String? token,
    _i2.AgentToken? info,
  }) {
    return AgentTokenCreated(
      token: token ?? this.token,
      info: info ?? this.info.copyWith(),
    );
  }
}
