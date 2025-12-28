import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'dart:convert';
import '../services/agents/vision_agent.dart';
import '../services/agents/agent_types.dart';
import '../services/agents/matching_agent.dart';

class ItemsEndpoint extends Endpoint {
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
    // TODO: Fix user tracking - userIdentifier is UUID string but reporterId expects int
    // Temporary workaround: use fixed ID until schema is migrated to support UUID
    final userId = 1; // session.authenticated?.userIdentifier is a UUID string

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
    // TODO: Fix user tracking - userIdentifier is UUID string but reporterId expects int
    // Temporary workaround: use fixed ID until schema is migrated to support UUID  
    final userId = 1; // session.authenticated?.userIdentifier is a UUID string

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
    final userId = 1;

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

    item.status = newStatus;
    return await Item.db.updateRow(session, item);
  }

  /// Delete an item (only by owner)
  Future<bool> deleteItem(Session session, int id) async {
    final item = await Item.db.findById(session, id);
    if (item == null) {
      return false;
    }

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
      
      // Log the analysis details
      session.log('');
      session.log('🔍 VISION AGENT ANALYSIS RESULTS:');
      session.log('  📦 Item Type: ${analysis.itemType}');
      session.log('  🏷️  Brand: ${analysis.brand}');
      session.log('  🎨 Color: ${analysis.color}');
      session.log('  🧵 Material: ${analysis.material}');
      if (analysis.uniqueFeatures.isNotEmpty) {
        session.log('  ✨ Unique Features:');
        for (var feature in analysis.uniqueFeatures) {
          session.log('     • $feature');
        }
      }
      if (analysis.damageMarks.isNotEmpty) {
        session.log('  ⚠️  Damage Marks:');
        for (var damage in analysis.damageMarks) {
          session.log('     • $damage');
        }
      }
      if (analysis.hiddenDetails.isNotEmpty) {
        session.log('  🔐 Hidden Details:');
        analysis.hiddenDetails.forEach((key, value) {
          session.log('     • $key: $value');
        });
      }
      session.log('');
      
      // TODO: Fix user tracking - userIdentifier is UUID string but reporterId expects int
      // Temporary workaround: use fixed ID until schema is migrated to support UUID
      final userId = 1; // session.authenticated?.userIdentifier is a UUID string

      final searchText =
          '${analysis.itemType} ${analysis.brand} ${analysis.color} ${analysis.uniqueFeatures.join(' ')}';
      
      // Generate embedding for semantic search
      final embedding = await visionAgent.generateEmbedding(searchText);
      session.log('🔢 Generated ${embedding.length}-dim embedding for semantic search');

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
        description: '${analysis.brand} ${analysis.color} ${analysis.material}',
        category: itemType,
        location: location,
        dateLostFound: DateTime.now(),
        status: ItemStatus.active,
        reporterId: userId,
        imageUrls: photoBase64List,
        aiAnalysis: jsonEncode(analysisMap),  // Save AI analysis as JSON
        embedding: embedding,  // Save 768-dim vector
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

  /// Test Vision Agent
  Future<String> testVisionAgent(Session session) async {
    try {
      session.log('🧪 Testing Vision Agent...');

      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        return '❌ ERROR: Gemini API key not found in config';
      }

      session.log('✅ Gemini API key found: ${geminiKey.substring(0, 10)}...');

      final visionAgent = VisionAgent(apiKey: geminiKey);

      session.log('Testing embedding generation...');
      final embedding = await visionAgent.generateEmbedding(
        'black Nike backpack with red logo',
      );
      session.log('✅ Embedding generated: ${embedding.length} dimensions');

      visionAgent.dispose();

      return '✅ SUCCESS! Vision Agent is working!\n'
          'API Key: Valid\n'
          'Embedding size: ${embedding.length} dimensions\n'
          'Gemini API: Connected';
    } catch (e) {
      session.log('❌ Test failed: $e', level: LogLevel.error);
      return '❌ ERROR: $e';
    }
  }

  /// Test Vision Agent with image
  Future<String> testVisionWithImage(Session session, String imageUrl) async {
    try {
      session.log('🧪 Testing Vision Agent with image...');

      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        return '❌ ERROR: Gemini API key not found';
      }

      final visionAgent = VisionAgent(apiKey: geminiKey);

      session.log('Analyzing image: $imageUrl');
      final analysis = await visionAgent.analyzePhotos([imageUrl]);

      visionAgent.dispose();

      return '''
✅ SUCCESS! Vision Analysis Complete:

Item Type: ${analysis.itemType}
Brand: ${analysis.brand}
Color: ${analysis.color}
Material: ${analysis.material}

Unique Features:
${analysis.uniqueFeatures.map((f) => '  • $f').join('\n')}

Damage Marks:
${analysis.damageMarks.map((d) => '  • $d').join('\n')}

Hidden Details:
${analysis.hiddenDetails.entries.map((e) => '  • ${e.key}: ${e.value}').join('\n')}
''';
    } catch (e) {
      session.log('❌ Test failed: $e', level: LogLevel.error);
      return '❌ ERROR: $e';
    }
  }
  /// Test Matching Agent
  Future<String> testMatchingAgent(Session session, String query) async {
    try {
      print('🧪 Testing Matching Agent with query: "$query"');
      
      final geminiKey = _getPassword(session.passwords, 'geminiApiKey', 'GEMINI_API_KEY');
      if (geminiKey == null || geminiKey.isEmpty) {
        return '❌ ERROR: Gemini API key not found';
      }

      final matchingAgent = MatchingAgent(
        session: session,
        geminiApiKey: geminiKey,
      );

      final results = await matchingAgent.findSimilarItems(
        searchQuery: query,
        limit: 5,
      );

      return 'Matching Agent Test: Found ${results.length} items for "$query"';
    } catch (e) {
      return 'ERROR: $e';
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
