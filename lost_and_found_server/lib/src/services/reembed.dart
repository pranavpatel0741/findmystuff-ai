import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/canonical.dart';
import 'agents/embedder.dart';
import 'agents/gemini_client.dart';
import 'agents/intake_vision/attributes.dart';

/// Gives every listed item a search vector from [embedder]'s model, so none
/// is left out of search: items listed before vectors were kept, and every
/// item after the embedding model changes.
///
/// Builds the vectors from the sealed attributes and photos already held,
/// without running vision again: that would change the sealed detail claims
/// are graded on. Returns how many items it re-embedded.
Future<int> reembedListed(Session session, Embedder embedder) async {
  var done = 0;
  for (final item in await staleListedItems(session, model: embedder.model)) {
    final text = await embedder.text(searchText(item));
    List<double>? image;
    final photos = await sealedPhotos(session, item.itemId);
    if (photos.isNotEmpty) {
      final first = photos.first;
      try {
        image = await embedder.image(
          first.buffer.asUint8List(first.offsetInBytes, first.lengthInBytes),
        );
      } catch (e) {
        session.log(
          'No image vector for item ${item.itemId}: $e',
          level: LogLevel.warning,
        );
      }
    }
    await recordSearchVectors(
      session,
      item.itemId,
      text: text,
      image: image,
      model: embedder.model,
    );
    done++;
  }
  return done;
}

/// The text an item is indexed by: its vision attributes in canonical form,
/// or, for an item with none, its category and where it was found.
String searchText(StaleItem item) {
  final raw = item.attributes;
  if (raw != null) {
    try {
      final attributes = VisionAttributes.fromModel(
        jsonDecode(raw) as Map<String, dynamic>,
        // Frames only matter for personal-detail flags, not for search.
        frameCount: 0,
      );
      final text = attributes.canonicalText(place: item.location);
      if (text.isNotEmpty) return text;
    } catch (_) {
      // Attributes from before intake-vision v2: fall through.
    }
  }
  return canonicalText(
    Canonical(category: [item.category], place: item.location),
  );
}

/// Re-embeds stale listed items in the background. Search queues it when it
/// finds any, so the seeker is not kept waiting.
class ReembedCall extends FutureCall<IntakeJob> {
  static const callName = 'reembed';

  /// Queues one run, replacing any already waiting.
  static Future<void> queue(Serverpod pod) async {
    await pod.cancelFutureCall(callName);
    await pod.futureCallWithDelay(
      callName,
      null,
      Duration.zero,
      identifier: callName,
    );
  }

  @override
  Future<void> invoke(Session session, IntakeJob? _) async {
    final key =
        session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) return;
    final gemini = GeminiClient(apiKey: key);
    try {
      final model = GeminiModels.from(session.passwords).embedding;
      final done = await reembedListed(
        session,
        GeminiEmbedder(gemini, model: model),
      );
      session.log('Re-embedded $done listed items');
    } finally {
      gemini.close();
    }
  }
}
