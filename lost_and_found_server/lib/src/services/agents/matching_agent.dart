import 'package:serverpod/serverpod.dart';
import '../../generated/protocol.dart';
import 'vision_agent.dart';

class MatchingAgent {
  final Session session;
  final String geminiApiKey;

  MatchingAgent({required this.session, required this.geminiApiKey});

  /// Find similar items using semantic search
  Future<List<Item>> findSimilarItems({
    required String searchQuery,
    int limit = 5,
  }) async {
    try {
      print('🔍 Matching Agent: Searching for "$searchQuery"...');

      // Generate embedding for search query
      final visionAgent = VisionAgent(apiKey: geminiApiKey);
      final queryEmbedding = await visionAgent.generateEmbedding(searchQuery);
      visionAgent.dispose();

      // TODO: Vector similarity search in database
      // For now, return all active items
      final items = await Item.db.find(
        session,
        where: (t) => t.status.equals(ItemStatus.active),
        orderBy: (t) => t.id,
        orderDescending: true,
        limit: limit,
      );

      print('✅ Found ${items.length} potential matches');
      return items;
    } catch (e) {
      print('❌ Matching failed: $e');
      throw Exception('Matching failed: $e');
    }
  }
}
