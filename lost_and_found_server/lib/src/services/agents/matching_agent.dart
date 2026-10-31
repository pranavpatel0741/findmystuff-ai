import 'package:serverpod/serverpod.dart';
import '../../generated/protocol.dart';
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

  /// Find similar items using semantic search with vector similarity
  Future<List<Item>> findSimilarItems({
    required String searchQuery,
    int limit = 5,
    double minSimilarity = 0.5,  // Only return items with >50% similarity
  }) async {
    try {
      print('🔍 Matching Agent: Searching for "$searchQuery"...');

      // Generate embedding for search query
      final visionAgent = VisionAgent(apiKey: geminiApiKey);
      final queryEmbedding = await visionAgent.generateEmbedding(
        searchQuery,
        query: true,
      );
      visionAgent.dispose();

      // Get all active items with embeddings
      final allItems = await Item.db.find(
        session,
        where: (t) => t.status.equals(ItemStatus.active),
      );

      // Only vectors from the current model are comparable. Older rows need
      // re-embedding; count them so they are not silently forgotten.
      final comparable = allItems
          .where((item) =>
              item.embedding != null &&
              item.embedding!.isNotEmpty &&
              item.embeddingModel == VisionAgent.embeddingModel)
          .toList();
      final stale = allItems.length - comparable.length;
      if (stale > 0) {
        session.log(
          'Matching skipped $stale items without a ${VisionAgent.embeddingModel} embedding',
          level: LogLevel.warning,
        );
      }

      // Calculate similarity scores
      final itemsWithScores = comparable.map((item) {
        final similarity = cosineSimilarity(queryEmbedding, item.embedding!);
        return MapEntry(item, similarity);
      }).where((entry) => entry.value >= minSimilarity)  // Filter by minimum similarity
      .toList();

      // Sort by similarity score (highest first)
      itemsWithScores.sort((a, b) => b.value.compareTo(a.value));

      // Take top results
      final results = itemsWithScores
          .take(limit)
          .map((entry) => entry.key)
          .toList();

      print('✅ Found ${results.length} matches above ${(minSimilarity * 100).toInt()}% similarity');
      if (results.isNotEmpty) {
        print('Top matches:');
        for (var entry in itemsWithScores.take(limit)) {
          print('  - ${entry.key.title}: ${(entry.value * 100).toStringAsFixed(1)}% similarity');
        }
      }
      
      return results;
    } catch (e) {
      print('❌ Matching failed: $e');
      throw Exception('Matching failed: $e');
    }
  }
}
