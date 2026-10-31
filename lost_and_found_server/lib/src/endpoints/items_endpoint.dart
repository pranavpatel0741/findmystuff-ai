import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;
import '../generated/protocol.dart';
import 'dart:convert';
import '../services/agents/vision_agent.dart';
import '../services/agents/matching_agent.dart';

class ItemsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The signed-in user. [requireLogin] guarantees there is one.
  static UuidValue _userId(Session session) =>
      session.authenticated!.authUserId;

  /// Report a lost item
  Future<Item> reportLost(
    Session session, {
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime dateLostFound,
    List<String>? imageUrls,
  }) async {
    final userId = _userId(session);

    final item = Item(
      type: ItemType.lost,
      title: title,
      description: description,
      category: category,
      location: location,
      dateLostFound: dateLostFound,
      status: ItemStatus.active,
      reporterId: userId,
      imageUrls: imageUrls,
    );

    return await Item.db.insertRow(session, item);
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
  }) async {
    final userId = _userId(session);

    final item = Item(
      type: ItemType.found,
      title: title,
      description: description,
      category: category,
      location: location,
      dateLostFound: dateLostFound,
      status: ItemStatus.active,
      reporterId: userId,
      imageUrls: imageUrls,
    );

    return await Item.db.insertRow(session, item);
  }

  /// Search items with filters
  Future<List<Item>> search(
    Session session, {
    ItemType? type,
    String? category,
    String? location,
    ItemStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    return await Item.db.find(
      session,
      where: category != null && category.isNotEmpty
          ? (t) => t.category.equals(category)
          : null,
      orderBy: (t) => t.id,
      orderDescending: true,
      limit: limit,
      offset: offset,
    );
  }

  /// Get a single item by ID
  Future<Item?> getById(Session session, int id) async {
    return await Item.db.findById(session, id);
  }

  /// Get all reports by current user
  Future<List<Item>> getMyReports(Session session) async {
    final userId = _userId(session);

    return await Item.db.find(
      session,
      where: (t) => t.reporterId.equals(userId),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
  }

  /// Update item status
  Future<Item> updateStatus(
    Session session,
    int id,
    ItemStatus newStatus,
  ) async {
    final item = await Item.db.findById(session, id);
    if (item == null) {
      throw Exception('Item not found');
    }
    _requireOwner(session, item);

    item.status = newStatus;
    return await Item.db.updateRow(session, item);
  }

  /// Delete an item (only by owner)
  Future<bool> deleteItem(Session session, int id) async {
    final item = await Item.db.findById(session, id);
    if (item == null) {
      return false;
    }
    _requireOwner(session, item);

    await Item.db.deleteRow(session, item);
    return true;
  }

  /// Search items using Matching Agent (semantic search)
  Future<List<Item>> searchWithMatching(
    Session session,
    String searchQuery, {
    int limit = 10,
  }) async {
    try {
      session.log('🔍 Semantic search: "$searchQuery"');
      
      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        throw Exception('Gemini API key not configured');
      }

      final matchingAgent = MatchingAgent(
        session: session,
        geminiApiKey: geminiKey,
      );

      final results = await matchingAgent.findSimilarItems(
        searchQuery: searchQuery,
        limit: limit,
      );

      session.log('✅ Found ${results.length} matching items');
      return results;
    } catch (e) {
      session.log('❌ Search failed: $e', level: LogLevel.error);
      rethrow;
    }
  }

  /// Get matching suggestions after reporting an item
  Future<List<Item>> getMatchingSuggestions(
    Session session,
    int itemId,
  ) async {
    try {
      session.log('🔍 Getting matching suggestions for item #$itemId');
      
      // Get the uploaded item
      final item = await Item.db.findById(session, itemId);
      if (item == null) {
        throw Exception('Item not found');
      }

      // Search for opposite type (if reporting lost, find found items and vice versa)
      final oppositeType = item.type == ItemType.lost ? ItemType.found : ItemType.lost;

      // Use the item's description as search query
      final searchQuery = '${item.title} ${item.description}';

      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        session.log('⚠️  Gemini API key not configured, returning empty suggestions');
        return [];
      }

      final matchingAgent = MatchingAgent(
        session: session,
        geminiApiKey: geminiKey,
      );

      final allMatches = await matchingAgent.findSimilarItems(
        searchQuery: searchQuery,
        limit: 20,
      );

      // Filter to only opposite type
      final suggestions = allMatches
          .where((m) => m.type == oppositeType)
          .take(5)
          .toList();

      session.log('✅ Found ${suggestions.length} potential matches (${oppositeType.name} items)');
      return suggestions;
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

      final userId = _userId(session);

      final searchText =
          '${analysis.itemType} ${analysis.brand} ${analysis.color} ${analysis.uniqueFeatures.join(' ')}';
      
      // Generate embedding for semantic search
      final embedding = await visionAgent.generateEmbedding(searchText);

      // Prepare AI analysis as JSON
      final analysisMap = {
        'itemType': analysis.itemType,
        'brand': analysis.brand,
        'color': analysis.color,
        'material': analysis.material,
        'uniqueFeatures': analysis.uniqueFeatures,
        'damageMarks': analysis.damageMarks,
        'hiddenDetails': analysis.hiddenDetails,
      };

      final item = Item(
        type: reportType == 'lost' ? ItemType.lost : ItemType.found,
        title: analysis.itemType,
        // Brand is sealed detail: it proves ownership, so it stays out of
        // fields other users can read.
        description: '${analysis.color} ${analysis.material}',
        category: itemType,
        location: location,
        dateLostFound: DateTime.now(),
        status: ItemStatus.active,
        reporterId: userId,
        imageUrls: photoBase64List,
        aiAnalysis: jsonEncode(analysisMap),  // Save AI analysis as JSON
        embedding: embedding,
        embeddingModel: VisionAgent.embeddingModel,
      );

      final savedItem = await Item.db.insertRow(session, item);
      visionAgent.dispose();

      session.log(
        '✅ ${reportType.toUpperCase()} item saved with ID: ${savedItem.id}',
      );

      // Return both the saved item and the raw analysis for the frontend.
      return {
        'item': savedItem,
        'analysis': {
          'itemType': analysis.itemType,
          'brand': analysis.brand,
          'color': analysis.color,
          'material': analysis.material,
          'uniqueFeatures': analysis.uniqueFeatures,
          'damageMarks': analysis.damageMarks,
          'hiddenDetails': analysis.hiddenDetails,
        },
      };
    } catch (e) {
      session.log('❌ Upload failed: $e', level: LogLevel.error);
      throw Exception('Failed to upload item: $e');
    }
  }

  /// Only the reporter may change or delete an item.
  static void _requireOwner(Session session, Item item) {
    if (item.reporterId != _userId(session)) {
      throw Exception('Only the reporter can change this item');
    }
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
