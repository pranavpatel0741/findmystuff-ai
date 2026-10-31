import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'dart:convert';
import '../seal/seal.dart';
import '../services/agents/vision_agent.dart';
import '../services/agents/matching_agent.dart';

/// Reports, as seen by a signed-in user. Their own reports come back whole;
/// anyone else's come back as an [ItemSummary] (I1). All item data goes
/// through a claimant-scoped [ScopedSession].
class ItemsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static ScopedSession _claimant(Session session) =>
      ScopedSession(session, scope: SessionScope.claimant);

  /// Report a lost item
  Future<Item> reportLost(
    Session session, {
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime dateLostFound,
    List<String>? imageUrls,
  }) {
    return _claimant(session).insertOwnItem(
      Item(
        type: ItemType.lost,
        title: title,
        description: description,
        category: category,
        location: location,
        dateLostFound: dateLostFound,
        status: ItemStatus.active,
        imageUrls: imageUrls,
      ),
    );
  }

  /// Report a found item
  Future<Item> reportFound(
    Session session, {
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime dateLostFound,
    List<String>? imageUrls,
  }) {
    return _claimant(session).insertOwnItem(
      Item(
        type: ItemType.found,
        title: title,
        description: description,
        category: category,
        location: location,
        dateLostFound: dateLostFound,
        status: ItemStatus.active,
        imageUrls: imageUrls,
      ),
    );
  }

  /// Search items with filters
  Future<List<ItemSummary>> search(
    Session session, {
    ItemType? type,
    String? category,
    String? location,
    ItemStatus? status,
    int limit = 50,
    int offset = 0,
  }) {
    return _claimant(session).summaries(
      category: category != null && category.isNotEmpty ? category : null,
      limit: limit,
      offset: offset,
    );
  }

  /// Get a single item by ID
  Future<ItemSummary?> getById(Session session, int id) {
    return _claimant(session).summary(id);
  }

  /// Get all reports by current user
  Future<List<Item>> getMyReports(Session session) {
    return _claimant(session).ownItems();
  }

  /// Update item status
  Future<Item> updateStatus(
    Session session,
    int id,
    ItemStatus newStatus,
  ) async {
    final claimant = _claimant(session);
    final item = await _ownItemOrThrow(claimant, id);
    return claimant.updateOwnItem(item.copyWith(status: newStatus));
  }

  /// Delete an item (only by owner)
  Future<bool> deleteItem(Session session, int id) async {
    final claimant = _claimant(session);
    final item = await _ownItemOrThrow(claimant, id);
    await claimant.deleteOwnItem(item);
    return true;
  }

  /// Search items using Matching Agent (semantic search)
  Future<List<ItemSummary>> searchWithMatching(
    Session session,
    String searchQuery, {
    int limit = 10,
  }) async {
    try {
      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        throw Exception('Gemini API key not configured');
      }

      final matches = await MatchingAgent(
        session: session,
        geminiApiKey: geminiKey,
      ).findSimilarItems(searchQuery: searchQuery, limit: limit);

      return _claimant(session).summaries(
        ids: [for (final m in matches) m.itemId],
      );
    } catch (e) {
      session.log('❌ Search failed: $e', level: LogLevel.error);
      rethrow;
    }
  }

  /// Get matching suggestions after reporting an item
  Future<List<ItemSummary>> getMatchingSuggestions(
    Session session,
    int itemId,
  ) async {
    try {
      final claimant = _claimant(session);
      final item = await _ownItemOrThrow(claimant, itemId);

      // Search for opposite type (if reporting lost, find found items and vice versa)
      final oppositeType = item.type == ItemType.lost ? ItemType.found : ItemType.lost;

      // Use the item's description as search query
      final searchQuery = '${item.title} ${item.description}';

      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        session.log('⚠️  Gemini API key not configured, returning empty suggestions');
        return [];
      }

      final matches = await MatchingAgent(
        session: session,
        geminiApiKey: geminiKey,
      ).findSimilarItems(searchQuery: searchQuery, limit: 20);

      return claimant.summaries(
        ids: [
          for (final m in matches.where((m) => m.type == oppositeType).take(5))
            m.itemId,
        ],
      );
    } catch (e) {
      session.log('❌ Failed to get suggestions: $e', level: LogLevel.error);
      return [];
    }
  }

  /// Upload item with AI vision analysis - handles BOTH lost and found
  /// Returns a map with the saved Item and the Vision analysis details.
  Future<Map<String, dynamic>> uploadItemWithVision(
    Session session,
    String itemType,
    List<String> photoBase64List,
    String location,
    String finderContact,
    String reportType,
  ) async {
    try {
      session.log(
        '📸 Uploading ${reportType.toUpperCase()} item with ${photoBase64List.length} photos...',
      );

      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        throw Exception('Gemini API key not configured');
      }

      final visionAgent = VisionAgent(apiKey: geminiKey);
      final analysis = await visionAgent.analyzePhotos(photoBase64List);

      // Session logs are stored; keep sealed details (serials, hidden
      // contents) out of them.
      session.log(
        'Vision analysis: ${analysis.itemType}, '
        '${analysis.uniqueFeatures.length} unique features, '
        '${analysis.damageMarks.length} damage marks',
      );

      final searchText =
          '${analysis.itemType} ${analysis.brand} ${analysis.color} ${analysis.uniqueFeatures.join(' ')}';

      // Generate embedding for semantic search
      final embedding = await visionAgent.generateEmbedding(searchText);
      visionAgent.dispose();

      final savedItem = await _claimant(session).insertOwnItem(
        Item(
          type: reportType == 'lost' ? ItemType.lost : ItemType.found,
          title: analysis.itemType,
          // Brand is sealed detail: it proves ownership, so it stays out of
          // the report itself.
          description: '${analysis.color} ${analysis.material}',
          category: itemType,
          location: location,
          dateLostFound: DateTime.now(),
          status: ItemStatus.active,
          imageUrls: photoBase64List,
        ),
        attributes: jsonEncode(analysis.toJson()),
        embedding: embedding,
        embeddingModel: VisionAgent.embeddingModel,
      );

      session.log(
        '✅ ${reportType.toUpperCase()} item saved with ID: ${savedItem.id}',
      );

      // The reporter sees the analysis of their own photos.
      return {
        'item': savedItem,
        'analysis': analysis.toJson(),
      };
    } catch (e) {
      session.log('❌ Upload failed: $e', level: LogLevel.error);
      throw Exception('Failed to upload item: $e');
    }
  }

  /// The caller's own report [id]. Someone else's report looks the same as
  /// a missing one, so ids cannot be probed for existence.
  static Future<Item> _ownItemOrThrow(ScopedSession claimant, int id) async {
    final item = await claimant.ownItem(id);
    if (item == null) {
      throw Exception('Only the reporter can change this item');
    }
    return item;
  }

  /// Helper method to get password from passwords.yaml or environment variable
  static String? _getPassword(dynamic passwords, String key1, String key2) {
    String? value;
    try {
      value = (passwords as dynamic).getString(key1) as String?;
    } catch (_) {
      try {
        value = (passwords as dynamic)[key1] as String?;
      } catch (_) {}
    }

    if (value != null && value.isNotEmpty) return value;

    try {
      value = (passwords as dynamic).getString(key2) as String?;
    } catch (_) {
      try {
        value = (passwords as dynamic)[key2] as String?;
      } catch (_) {}
    }

    return value;
  }
}
