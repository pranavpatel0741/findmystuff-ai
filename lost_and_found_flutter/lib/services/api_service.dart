import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String baseUrl = 'http://localhost:8080';

  /// Helper: Compress and convert photos to base64
  Future<List<String>> _convertPhotosToBase64(List<XFile> photos) async {
    List<String> photoBase64List = [];
    for (var i = 0; i < photos.length; i++) {
      print('📷 Compressing photo ${i + 1}/${photos.length}...');
      final bytes = await photos[i].readAsBytes();

      // Decode image
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        print('❌ Failed to decode image ${i + 1}');
        continue;
      }

      // Resize if too large (max 1024px on longest side)
      if (image.width > 1024 || image.height > 1024) {
        image = img.copyResize(
          image,
          width: image.width > image.height ? 1024 : null,
          height: image.height > image.width ? 1024 : null,
        );
      }

      // Compress to JPEG with 85% quality
      final compressedBytes = img.encodeJpg(image, quality: 85);
      final base64Image = base64Encode(compressedBytes);
      photoBase64List.add(base64Image);

      print(
        '✅ Photo ${i + 1}: ${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB → ${(compressedBytes.length / 1024 / 1024).toStringAsFixed(2)} MB',
      );
    }
    return photoBase64List;
  }

  /// Report a FOUND item with Vision Agent
  Future<Map<String, dynamic>> reportFoundItem({
    required String title,
    required String category,
    required String description,
    required String location,
    required DateTime dateLostFound,
    required List<XFile> photos,
  }) async {
    print('🚀 REPORT FOUND ITEM - Using Vision Agent');

    try {
      final photoBase64List = await _convertPhotosToBase64(photos);

      final response = await http.post(
        Uri.parse('$baseUrl/items/uploadItemWithVision'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'itemType': category,
          'photoBase64List': photoBase64List,
          'location': location,
          'finderContact': 'user@example.com',
          'reportType': 'found',
        }),
      );

        if (response.statusCode == 200) {
          final result = jsonDecode(response.body) as Map<String, dynamic>;
          print('✅ Found item analyzed!');
          
          // Fetch matching suggestions
          final itemId = result['item']['id'] as int;
          final suggestions = await getMatchingSuggestions(itemId);
          
          // Return the whole response with suggestions
          return {
            ...result,
            'matchingSuggestions': suggestions,
          };
        } else {
          throw Exception('Server error: ${response.statusCode}');
        }
    } catch (e) {
      print('❌ Error: $e');
      rethrow;
    }
  }

  /// Report a LOST item with Vision Agent
  Future<Map<String, dynamic>> reportLostItem({
    required String title,
    required String category,
    required String description,
    required String location,
    required DateTime dateLostFound,
    required List<XFile> photos,
  }) async {
    print('🚀 REPORT LOST ITEM - Using Vision Agent');

    try {
      final photoBase64List = await _convertPhotosToBase64(photos);

      final response = await http.post(
        Uri.parse('$baseUrl/items/uploadItemWithVision'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'itemType': category,
          'photoBase64List': photoBase64List,
          'location': location,
          'finderContact': 'user@example.com',
          'reportType': 'lost',
        }),
      );

        if (response.statusCode == 200) {
          final result = jsonDecode(response.body) as Map<String, dynamic>;
          print('✅ Lost item analyzed!');
          
          // Fetch matching suggestions
          final itemId = result['item']['id'] as int;
          final suggestions = await getMatchingSuggestions(itemId);
          
          // Return the whole response with suggestions
          return {
            ...result,
            'matchingSuggestions': suggestions,
          };
        } else {
          throw Exception('Server error: ${response.statusCode}');
        }
    } catch (e) {
      print('❌ Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createClaim({
    required int itemId,
    required String notes,
    List<XFile>? photos,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return {
      'success': true,
      'claimId': DateTime.now().millisecondsSinceEpoch,
      'message': 'Claim submitted',
    };
  }

  Future<List<Map<String, dynamic>>> searchItems({
    String? query,
    String? category,
    String? location,
  }) async {
    try {
      print('🔍 Searching with Matching Agent: "$query"');

      final response = await http.post(
        Uri.parse('$baseUrl/items/searchWithMatching'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'searchQuery': query ?? '',
          'limit': 10,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> items = jsonDecode(response.body);
        print('✅ Found ${items.length} matching items');
        return items.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Search error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMatchingSuggestions(int itemId) async {
    try {
      print('🔍 Getting matching suggestions for item $itemId');

      final response = await http.post(
        Uri.parse('$baseUrl/items/getMatchingSuggestions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'itemId': itemId}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> suggestions = jsonDecode(response.body);
        print('✅ Found ${suggestions.length} potential matches');
        return suggestions.cast<Map<String, dynamic>>();
      } else {
        print('⚠️  No suggestions available');
        return [];
      }
    } catch (e) {
      print('❌ Suggestion error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMyReports() async {
    await Future.delayed(const Duration(seconds: 1));
    return List.generate(
      3,
      (index) => {
        'id': index,
        'type': index % 2 == 0 ? 'lost' : 'found',
        'title': index % 2 == 0 ? 'My Lost Item' : 'My Found Item',
        'category': 'Electronics',
        'location': 'Library',
        'date': DateTime.now()
            .subtract(Duration(days: index))
            .toIso8601String(),
        'photoUrl': null,
        'status': ['active', 'claimed', 'matched'][index % 3],
        'description': 'Item description',
      },
    );
  }

  Future<Map<String, dynamic>> getItemDetails(int itemId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'id': itemId,
      'title': 'Sample Item',
      'category': 'Electronics',
      'description': 'Detailed description',
      'location': 'Library - 2nd Floor',
      'date': DateTime.now()
          .subtract(const Duration(days: 2))
          .toIso8601String(),
      'photoUrls': [],
      'status': 'active',
      'contactInfo': 'Contact via app',
    };
  }
}
