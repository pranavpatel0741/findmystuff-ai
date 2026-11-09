import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/gemini_client.dart';
import 'agents/intake_check/intake_check_agent.dart';
import 'agents/intake_vision/intake_vision_agent.dart';
import 'agents/embedder.dart';
import 'blur_view.dart';
import 'intake_check_call.dart';
import 'rematch.dart';

/// The ingest pipeline that runs after a desk logs an item, so the desk
/// never waits for it: intake-vision, then the search vector, the intake
/// check, then blur-view and publication.
class IntakeVisionCall extends FutureCall<IntakeJob> {
  static const callName = 'intakeVision';

  /// Waits before each retry. After the last one the item stays `received`
  /// and needs an admin.
  static const retryDelays = [
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 30),
  ];

  @override
  Future<void> invoke(Session session, IntakeJob? job) async {
    if (job == null) return;
    final key =
        session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      session.log(
        'Intake pipeline skipped for item ${job.itemId}: no Gemini key',
        level: LogLevel.warning,
      );
      return;
    }

    final gemini = GeminiClient(apiKey: key);
    final models = GeminiModels.from(session.passwords);
    try {
      await process(
        session,
        job,
        agent: IntakeVisionAgent(
          gemini,
          model: models.vision,
          resolution: models.visionResolution,
          thinking: models.visionThinking,
        ),
        embedder: GeminiEmbedder(gemini, model: models.embedding),
        checker: IntakeCheckCall.checkerFor(gemini, session),
      );
      session.log(
        'Intake item ${job.itemId} (${models.vision}, '
        '${models.visionResolution.name} photos, '
        '${models.visionThinking.name} thinking): ${gemini.usage}',
      );
    } catch (e) {
      if (job.attempt < retryDelays.length) {
        session.log(
          'Intake pipeline failed for item ${job.itemId} '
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
          'Intake pipeline gave up on item ${job.itemId}; it stays received '
          'until an admin looks at it: $e',
          level: LogLevel.error,
        );
      }
    } finally {
      gemini.close();
    }
  }

  /// One run of the pipeline for [job]. Separate from [invoke] so tests can
  /// hand it a fake agent, embedder and [checker]; without a checker the
  /// intake check is skipped.
  static Future<void> process(
    Session session,
    IntakeJob job, {
    required IntakeVisionAgent agent,
    required Embedder embedder,
    IntakeCheckAgent? checker,
  }) async {
    final photos = [
      for (final data in await sealedPhotos(session, job.itemId))
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    ];
    if (photos.isEmpty) return;

    final attributes = await agent.analyze(
      photos,
      category: job.category,
      finderNote: await sealedFinderNote(session, job.itemId),
    );
    final embedding = await embedder.text(
      attributes.canonicalText(place: job.location),
    );
    // Index the sharp photo; seekers only ever see the blurred one. An image
    // vector helps matching but is not required.
    List<double>? imageEmbedding;
    try {
      imageEmbedding = await embedder.image(photos.first);
    } catch (e) {
      session.log(
        'No image vector for item ${job.itemId}: $e',
        level: LogLevel.warning,
      );
    }

    await recordVisionOutput(
      session,
      job.itemId,
      title: attributes.category.firstOrNull ?? job.category,
      description: [
        attributes.mainColour,
        attributes.material,
      ].whereType<String>().join(' '),
      attributes: jsonEncode(attributes.toJson()),
      embedding: embedding,
      embeddingModel: embedder.model,
      imageEmbedding: imageEmbedding,
      visionModel: agent.model,
      visionPrompt: IntakeVisionAgent.promptVersion,
      visionSkill: agent.skillFor(job.category).id,
      piiFrames: attributes.piiFrames,
      unverifiable: attributes.unverifiable,
    );

    // What the finder photographed inside: read once, sealed, never shown.
    final contentsPhoto = await sealedContentsPhoto(session, job.itemId);
    if (contentsPhoto != null) {
      await recordContents(
        session,
        job.itemId,
        await agent.readContents(contentsPhoto),
        prompt: IntakeVisionAgent.contentsPromptVersion,
      );
    }

    // A second model checks what was recorded before any of it becomes an
    // ownership question; what it can't confirm waits for desk staff. The
    // item is listed either way.
    if (checker != null) {
      try {
        await IntakeCheckCall.run(
          session,
          job.itemId,
          checker: checker,
          photos: photos,
        );
      } catch (e) {
        session.log(
          'Intake check failed for item ${job.itemId}; staff can run it '
          'again: $e',
          level: LogLevel.warning,
        );
      }
    }

    // The public image comes from a frame with no legible personal details.
    // With none, the item is still listed, without a picture: an owner who
    // can't find it is worse off than one who can't see it.
    final safe = [
      for (final (i, photo) in photos.indexed)
        if (!attributes.piiFrames.contains(i)) photo,
    ];
    if (safe.isEmpty) {
      session.log(
        'Item ${job.itemId} listed without a photo: personal details in '
        'every frame',
        level: LogLevel.warning,
      );
    }

    await publishItem(
      session,
      job.itemId,
      blurredImage: safe.isEmpty ? null : blurForPublic(safe.first),
      coarseAttrs: {
        'category': job.category,
        if (attributes.mainColour != null) 'colour': attributes.mainColour!,
      },
    );

    // Tell seekers whose open reports this item could match.
    try {
      await rematchNewItem(session, job.itemId, model: embedder.model);
    } catch (e) {
      session.log(
        'Re-match after publishing item ${job.itemId} failed: $e',
        level: LogLevel.warning,
      );
    }
  }
}
