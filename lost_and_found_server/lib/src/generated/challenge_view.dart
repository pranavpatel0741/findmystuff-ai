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
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i2;

abstract class ChallengeView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ChallengeView._({
    required this.claimId,
    required this.questions,
    required this.unverifiable,
  });

  factory ChallengeView({
    required int claimId,
    required List<String> questions,
    required bool unverifiable,
  }) = _ChallengeViewImpl;

  factory ChallengeView.fromJson(Map<String, dynamic> jsonSerialization) {
    return ChallengeView(
      claimId: jsonSerialization['claimId'] as int,
      questions: _i2.Protocol().deserialize<List<String>>(
        jsonSerialization['questions'],
      ),
      unverifiable: jsonSerialization['unverifiable'] as bool,
    );
  }

  int claimId;

  List<String> questions;

  bool unverifiable;

  /// Returns a shallow copy of this [ChallengeView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ChallengeView copyWith({
    int? claimId,
    List<String>? questions,
    bool? unverifiable,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ChallengeView',
      'claimId': claimId,
      'questions': questions.toJson(),
      'unverifiable': unverifiable,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ChallengeView',
      'claimId': claimId,
      'questions': questions.toJson(),
      'unverifiable': unverifiable,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _ChallengeViewImpl extends ChallengeView {
  _ChallengeViewImpl({
    required int claimId,
    required List<String> questions,
    required bool unverifiable,
  }) : super._(
         claimId: claimId,
         questions: questions,
         unverifiable: unverifiable,
       );

  /// Returns a shallow copy of this [ChallengeView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ChallengeView copyWith({
    int? claimId,
    List<String>? questions,
    bool? unverifiable,
  }) {
    return ChallengeView(
      claimId: claimId ?? this.claimId,
      questions: questions ?? this.questions.map((e0) => e0).toList(),
      unverifiable: unverifiable ?? this.unverifiable,
    );
  }
}
