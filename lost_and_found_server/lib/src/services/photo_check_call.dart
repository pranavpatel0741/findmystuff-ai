import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/gemini_client.dart';
import 'agents/photo_check/photo_check_agent.dart';
import 'challenge.dart';

/// Checks a claimant's own photo against the item's record in the
/// background, so the claimant isn't kept waiting and a failed call is
/// retried.
class PhotoCheckCall extends FutureCall<PhotoCheckJob> {
  static const callName = 'photoCheck';

  /// Waits before each retry. After the last one the check is marked
  /// failed and staff decide without it.
  static const retryDelays = [
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 30),
  ];

  @override
  Future<void> invoke(Session session, PhotoCheckJob? job) async {
    if (job == null) return;
    final key =
        session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      session.log(
        'Photo check skipped for claim ${job.claimId}: no Gemini key',
        level: LogLevel.warning,
      );
      await failPhotoCheck(session, job.claimId);
      return;
    }

    final gemini = GeminiClient(apiKey: key);
    final models = GeminiModels.from(session.passwords);
    try {
      await process(
        session,
        job,
        agent: PhotoCheckAgent(
          gemini,
          model: models.vision,
          resolution: models.visionResolution,
          thinking: models.visionThinking,
        ),
      );
      session.log('Photo check, claim ${job.claimId}: ${gemini.usage}');
    } catch (e) {
      if (job.attempt < retryDelays.length) {
        session.log(
          'Photo check failed for claim ${job.claimId} '
          '(attempt ${job.attempt + 1}), retrying: $e',
          level: LogLevel.warning,
        );
        await session.serverpod.futureCallWithDelay(
          callName,
          job.copyWith(attempt: job.attempt + 1),
          retryDelays[job.attempt],
        );
      } else {
        session.log(
          'Photo check gave up on claim ${job.claimId}: $e',
          level: LogLevel.error,
        );
        await failPhotoCheck(session, job.claimId);
      }
    } finally {
      gemini.close();
    }
  }

  /// One run of the check for [job]. Separate from [invoke] so tests can
  /// hand it a fake agent.
  static Future<void> process(
    Session session,
    PhotoCheckJob job, {
    required PhotoCheckAgent agent,
  }) async {
    final input = await photoCheckInput(session, job.claimId);
    if (input == null) return;
    final sealed = input.sealed;
    final details = photoCheckDetails(
      attributes: sealed?.attributes,
      contentsInside: sealed?.contentsInside ?? const [],
      added: staffAdded(sealed?.staffDetails ?? const []),
    );
    final results = await agent.compare(
      ownerPhoto: input.ownerPhoto,
      itemPhotos: input.itemPhotos,
      details: details,
    );
    await recordPhotoCheck(
      session,
      job.claimId,
      details: details,
      results: results,
      model: agent.model,
      prompt: PhotoCheckAgent.promptVersion,
    );
  }
}
