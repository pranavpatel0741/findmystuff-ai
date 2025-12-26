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
        final result = jsonDecode(response.body);
        print('✅ Found item analyzed!');
        return {
          'success': true,
          'itemId': result['id'],
          'message': 'Item analyzed successfully',
          'analysis': result,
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
        final result = jsonDecode(response.body);
        print('✅ Lost item analyzed!');
        return {
          'success': true,
          'itemId': result['id'],
          'message': 'Item analyzed successfully',
          'analysis': result,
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
    await Future.delayed(const Duration(seconds: 1));
    return List.generate(
      5,
      (index) => {
        'id': index,
        'title': 'Sample Item ${index + 1}',
        'category': category ?? 'Electronics',
        'location': location ?? 'Library',
        'date': DateTime.now()
            .subtract(Duration(days: index))
            .toIso8601String(),
        'photoUrl': null,
        'status': index == 0 ? 'active' : 'claimed',
        'description': 'Sample description',
      },
    );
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
