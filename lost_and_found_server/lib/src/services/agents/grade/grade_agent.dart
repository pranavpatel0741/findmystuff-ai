import 'dart:convert';

import '../../../generated/protocol.dart';
import '../../challenge.dart';
import '../gemini_client.dart';
import 'prompt.dart';

/// Agent 6, grade: one claimant answer against one sealed feature, one call
/// at a time, so the model can never form an overall impression.
///
/// Returns only consistent, inconsistent or unclear. No score, no
/// confidence, no summary, and no release decision: the pass rule is
/// applied in code ([challengePassed]) and a person decides.
class GradeAgent {
  GradeAgent(this._model);

  static const modelId = 'gemini-3.7-flash';
  static const promptVersion = gradePromptVersion;

  final JsonModel _model;

  Future<GradeResult> grade({
    required ChallengeFeature feature,
    required String answer,
  }) async {
    final text = answer.trim();
    // Nothing to compare, or a bare label in place of a description: no
    // need to ask a model.
    if (text.length < 3 ||
        GradeResult.values.any((r) => text.toLowerCase() == r.name)) {
      return GradeResult.unclear;
    }

    final json = await _model.generateJson(
      model: modelId,
      system: gradeSystemPrompt(feature.kind),
      schema: gradeSchema,
      temperature: 0,
      parts: [
        {
          // The answer is a value inside JSON, never part of the
          // instructions (I3).
          'text': jsonEncode({
            'question': feature.question,
            'sealed_feature': feature.detail,
            'claimant_answer': text,
          }),
        },
      ],
    );
    final result = json['result'];
    return GradeResult.values.firstWhere(
      (r) => r.name == result,
      orElse: () => GradeResult.unclear,
    );
  }
}
