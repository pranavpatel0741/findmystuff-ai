import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/vision_agent.dart';

/// Runs the Vision Agent on a finder's photos after intake, so the finder
/// never waits for it.
class IntakeVisionCall extends FutureCall<IntakeJob> {
  static const callName = 'intakeVision';

  @override
  Future<void> invoke(Session session, IntakeJob? job) async {
    if (job == null) return;
    final key = session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      session.log(
        'Intake vision skipped for item ${job.itemId}: no Gemini key',
        level: LogLevel.warning,
      );
      return;
    }

    final photos = await sealedPhotos(session, job.itemId);
    if (photos.isEmpty) return;

    final agent = VisionAgent(apiKey: key);
    try {
      final (analysis, embedding) = await agent.analyzeForIndex([
        for (final photo in photos)
          base64Encode(
            photo.buffer.asUint8List(photo.offsetInBytes, photo.lengthInBytes),
          ),
      ]);
      await recordVisionOutput(
        session,
        job.itemId,
        title: analysis.itemType,
        description: '${analysis.color} ${analysis.material}',
        attributes: jsonEncode(analysis.toJson()),
        embedding: embedding,
        embeddingModel: VisionAgent.embeddingModel,
      );
      session.log('Intake vision done for item ${job.itemId}');
    } finally {
      agent.dispose();
    }
  }
}
