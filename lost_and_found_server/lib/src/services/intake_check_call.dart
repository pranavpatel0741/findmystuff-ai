import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/gemini_client.dart';
import 'agents/intake_check/intake_check_agent.dart';
import 'challenge.dart';
import 'detail_checks.dart';

/// Runs the intake check on an item again, when staff ask for it. The
/// intake pipeline runs it the first time (IntakeVisionCall).
class IntakeCheckCall extends FutureCall<IntakeJob> {
  static const callName = 'intakeCheck';

  @override
  Future<void> invoke(Session session, IntakeJob? job) async {
    if (job == null) return;
    final key =
        session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      session.log(
        'Intake check skipped for item ${job.itemId}: no Gemini key',
        level: LogLevel.warning,
      );
      return;
    }
    final gemini = GeminiClient(apiKey: key);
    try {
      await run(session, job.itemId, checker: checkerFor(gemini, session));
      session.log('Intake check, item ${job.itemId}: ${gemini.usage}');
    } catch (e) {
      session.log(
        'Intake check failed for item ${job.itemId}: $e',
        level: LogLevel.warning,
      );
    } finally {
      gemini.close();
    }
  }

  /// The intake check on the configured vision model.
  static IntakeCheckAgent checkerFor(GeminiClient gemini, Session session) {
    final models = GeminiModels.from(session.passwords);
    return IntakeCheckAgent(
      gemini,
      model: models.vision,
      resolution: models.visionResolution,
      thinking: models.visionThinking,
    );
  }

  /// Checks item [itemId]'s recorded details against its photos with
  /// [checker], keeps staff decisions already made, and records the result
  /// with whether questions can still be built ([Item] unverifiable).
  static Future<void> run(
    Session session,
    int itemId, {
    required IntakeCheckAgent checker,
    List<Uint8List>? photos,
  }) async {
    final sealed = await sealedSummaryFor(session, itemId);
    final targets = checkTargets(sealed?.allAttributes);
    if (sealed == null || targets.isEmpty) return;
    final images =
        photos ??
        [
          for (final data in await sealedPhotos(session, itemId))
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ];
    if (images.isEmpty) return;
    final checks = mergeStaffDecisions(
      await checker.check(photos: images, targets: targets),
      sealed.checks,
    );
    final features = challengeFeatures(
      attributes: usableAttributes(sealed.allAttributes, checks),
      contentsInside: sealed.contentsInside,
      added: staffAdded(sealed.staffDetails),
    );
    await recordDetailChecks(
      session,
      itemId,
      checks,
      model: checker.model,
      prompt: IntakeCheckAgent.promptVersion,
      unverifiable: selectChallenge(features).unverifiable,
    );
  }
}
