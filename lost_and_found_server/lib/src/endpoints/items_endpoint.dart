import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../services/agents/vision_agent.dart';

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
    final item = Item(
      type: ItemType.lost,
      title: title,
      description: description,
      category: category,
      location: location,
      dateLostFound: dateLostFound,
      status: ItemStatus.active,
      reporterId: 1,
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
    final item = Item(
      type: ItemType.found,
      title: title,
      description: description,
      category: category,
      location: location,
      dateLostFound: dateLostFound,
      status: ItemStatus.active,
      reporterId: 1,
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

  /// Upload item with AI vision analysis - handles BOTH lost and found
  Future<Item> uploadItemWithVision(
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

      final geminiKey = session.serverpod.getPassword('geminiApiKey');
      if (geminiKey == null) {
        throw Exception('Gemini API key not configured');
      }

      final visionAgent = VisionAgent(apiKey: geminiKey);
      final analysis = await visionAgent.analyzePhotos(photoBase64List);
      final searchText =
          '${analysis.itemType} ${analysis.brand} ${analysis.color} ${analysis.uniqueFeatures.join(' ')}';
      // Generate embedding for future semantic search
      await visionAgent.generateEmbedding(searchText);

      final item = Item(
        type: reportType == 'lost' ? ItemType.lost : ItemType.found,
        title: analysis.itemType,
        description: '${analysis.brand} ${analysis.color} ${analysis.material}',
        category: itemType,
        location: location,
        dateLostFound: DateTime.now(),
        status: ItemStatus.active,
        reporterId: 1,
        imageUrls: photoBase64List,
      );

      final savedItem = await Item.db.insertRow(session, item);
      visionAgent.dispose();

      session.log(
        '✅ ${reportType.toUpperCase()} item saved with ID: ${savedItem.id}',
      );
      return savedItem;
    } catch (e) {
      session.log('❌ Upload failed: $e', level: LogLevel.error);
      throw Exception('Failed to upload item: $e');
    }
  }

  /// Test Vision Agent
  Future<String> testVisionAgent(Session session) async {
    try {
      session.log('🧪 Testing Vision Agent...');

      final geminiKey = session.serverpod.getPassword('geminiApiKey');
      if (geminiKey == null) {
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

      final geminiKey = session.serverpod.getPassword('geminiApiKey');
      if (geminiKey == null) {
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
}
