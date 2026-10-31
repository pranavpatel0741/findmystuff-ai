import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/gemini_client.dart';
import 'agents/intake_vision/intake_vision_agent.dart';
import 'agents/vision_agent.dart';
import 'blur_view.dart';

/// The ingest pipeline that runs after a finder submits, so the finder never
/// waits for it: intake-vision, then the search vector, then blur-view and
/// publication.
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
    try {
      await process(
        session,
        job,
        agent: IntakeVisionAgent(gemini),
        embed: (text) => gemini.embed(
          model: VisionAgent.embeddingModel,
          text: text,
          dimensions: VisionAgent.embeddingDimensions,
        ),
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
  /// hand it a fake agent and embedder.
  static Future<void> process(
    Session session,
    IntakeJob job, {
    required IntakeVisionAgent agent,
    required Future<List<double>> Function(String text) embed,
  }) async {
    final photos = [
      for (final data in await sealedPhotos(session, job.itemId))
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    ];
    if (photos.isEmpty) return;

    final attributes = await agent.analyze(photos, category: job.category);
    final embedding = await embed(attributes.canonicalText());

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
      embeddingModel: VisionAgent.embeddingModel,
      visionModel: IntakeVisionAgent.modelId,
      visionPrompt: IntakeVisionAgent.promptVersion,
      piiFrames: attributes.piiFrames,
      unverifiable: attributes.unverifiable,
    );

    // The public image comes from a frame with no legible personal details.
    final safe = [
      for (final (i, photo) in photos.indexed)
        if (!attributes.piiFrames.contains(i)) photo,
    ];
    if (safe.isEmpty) {
      session.log(
        'Item ${job.itemId} not published: personal details in every frame',
        level: LogLevel.warning,
      );
      return;
    }

    await publishItem(
      session,
      job.itemId,
      blurredImage: blurForPublic(safe.first),
      coarseAttrs: {
        'category': job.category,
        if (attributes.mainColour != null) 'colour': attributes.mainColour!,
      },
    );
  }
}
