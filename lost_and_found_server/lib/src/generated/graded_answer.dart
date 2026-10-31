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
import 'grade_result.dart' as _i2;

abstract class GradedAnswer
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GradedAnswer._({
    required this.question,
    required this.sealedDetail,
    required this.source,
    required this.answer,
    required this.result,
  });

  factory GradedAnswer({
    required String question,
    required String sealedDetail,
    required String source,
    required String answer,
    required _i2.GradeResult result,
  }) = _GradedAnswerImpl;

  factory GradedAnswer.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradedAnswer(
      question: jsonSerialization['question'] as String,
      sealedDetail: jsonSerialization['sealedDetail'] as String,
      source: jsonSerialization['source'] as String,
      answer: jsonSerialization['answer'] as String,
      result: _i2.GradeResult.fromJson((jsonSerialization['result'] as String)),
    );
  }

  String question;

  String sealedDetail;

  String source;

  String answer;

  _i2.GradeResult result;

  /// Returns a shallow copy of this [GradedAnswer]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradedAnswer copyWith({
    String? question,
    String? sealedDetail,
    String? source,
    String? answer,
    _i2.GradeResult? result,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradedAnswer',
      'question': question,
      'sealedDetail': sealedDetail,
      'source': source,
      'answer': answer,
      'result': result.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GradedAnswer',
      'question': question,
      'sealedDetail': sealedDetail,
      'source': source,
      'answer': answer,
      'result': result.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _GradedAnswerImpl extends GradedAnswer {
  _GradedAnswerImpl({
    required String question,
    required String sealedDetail,
    required String source,
    required String answer,
    required _i2.GradeResult result,
  }) : super._(
         question: question,
         sealedDetail: sealedDetail,
         source: source,
         answer: answer,
         result: result,
       );

  /// Returns a shallow copy of this [GradedAnswer]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradedAnswer copyWith({
    String? question,
    String? sealedDetail,
    String? source,
    String? answer,
    _i2.GradeResult? result,
  }) {
    return GradedAnswer(
      question: question ?? this.question,
      sealedDetail: sealedDetail ?? this.sealedDetail,
      source: source ?? this.source,
      answer: answer ?? this.answer,
      result: result ?? this.result,
    );
  }
}
