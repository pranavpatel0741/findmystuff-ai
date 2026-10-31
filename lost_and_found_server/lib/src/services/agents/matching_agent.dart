import 'package:serverpod/serverpod.dart';
import '../../seal/seal.dart';
import 'vision_agent.dart';
import 'dart:math' as math;

class MatchingAgent {
  final Session session;
  final String geminiApiKey;

  MatchingAgent({required this.session, required this.geminiApiKey});

  /// Calculate cosine similarity between two vectors. Vectors of different
  /// lengths come from different models; scoring them 0 would silently hide
  /// an item, so it raises instead.
  double cosineSimilarity(List<double> vec1, List<double> vec2) {
    if (vec1.length != vec2.length) {
      throw StateError(
        'Embedding dimension mismatch: ${vec1.length} vs ${vec2.length}',
      );
    }

    double dotProduct = 0.0;
    double norm1 = 0.0;
    double norm2 = 0.0;

    for (int i = 0; i < vec1.length; i++) {
      dotProduct += vec1[i] * vec2[i];
      norm1 += vec1[i] * vec1[i];
      norm2 += vec2[i] * vec2[i];
    }

    if (norm1 == 0 || norm2 == 0) return 0.0;

    return dotProduct / (math.sqrt(norm1) * math.sqrt(norm2));
  }

  /// Find reports similar to [searchQuery]. Returns their sealed vectors,
  /// most similar first; callers keep only ids and type, turning them into
  /// public summaries. Ranking (top-N, floor) is rebuilt to spec in M4.
  Future<List<SealedVector>> findSimilarItems({
    required String searchQuery,
    int limit = 5,
    double minSimilarity = 0.5,
  }) async {
    try {
      final visionAgent = VisionAgent(apiKey: geminiApiKey);
      final queryEmbedding = await visionAgent.generateEmbedding(
        searchQuery,
        query: true,
      );
      visionAgent.dispose();

      // Only vectors from the current model are comparable. Older reports
      // need re-embedding; count them so they are not silently forgotten.
      final (vectors, skipped) = await activeVectors(
        session,
        model: VisionAgent.embeddingModel,
      );
      if (skipped > 0) {
        session.log(
          'Matching skipped $skipped items without a ${VisionAgent.embeddingModel} embedding',
          level: LogLevel.warning,
        );
      }

      final scored =
          [
              for (final v in vectors)
                (v, cosineSimilarity(queryEmbedding, v.embedding)),
            ].where((e) => e.$2 >= minSimilarity).toList()
            ..sort((a, b) => b.$2.compareTo(a.$2));

      final results = [for (final e in scored.take(limit)) e.$1];
      session.log('Matching found ${results.length} items');
      return results;
    } catch (e) {
      throw Exception('Matching failed: $e');
    }
  }
}
