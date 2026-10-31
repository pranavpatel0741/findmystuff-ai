import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../main.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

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

  /// Hand in a FOUND item: photos, a category, one-tap flags and where it
  /// was found. Returns the receipt number; vision runs on the server
  /// afterwards.
  Future<int> submitFoundItem({
    required List<XFile> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    required Duration timeTaken,
  }) async {
    return client.intake.submitFound(
      photos: await _convertPhotosToBase64(photos),
      category: category,
      flags: flags,
      location: location,
      intakeMillis: timeTaken.inMilliseconds,
    );
  }

  /// Report a LOST item with Vision Agent
  Future<Map<String, dynamic>> reportLostItem({
    required String title,
    required String category,
    required String description,
    required String location,
    required DateTime dateLostFound,
    required List<XFile> photos,
  }) => _uploadWithVision('lost', category, location, photos);

  /// Uploads through the Serverpod client so the call carries the user's
  /// sign-in and goes to the configured server.
  Future<Map<String, dynamic>> _uploadWithVision(
    String reportType,
    String category,
    String location,
    List<XFile> photos,
  ) async {
    final photoBase64List = await _convertPhotosToBase64(photos);
    final result = await client.items.uploadItemWithVision(
      category,
      photoBase64List,
      location,
      '',
      reportType,
    );
    final item = result['item'];
    final itemId = item is Item ? item.id! : (item as Map)['id'] as int;
    return {
      ...result,
      'matchingSuggestions': await getMatchingSuggestions(itemId),
    };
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

  /// Other users' reports come back as summaries: type, category, status
  /// and date only.
  Future<List<Map<String, dynamic>>> searchItems({
    String? query,
    String? category,
    String? location,
  }) async {
    try {
      final items = await client.items.searchWithMatching(
        query ?? '',
        limit: 10,
      );
      return [for (final i in items) i.toJson()];
    } catch (e) {
      print('❌ Search error: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getMatchingSuggestions(int itemId) async {
    try {
      final items = await client.items.getMatchingSuggestions(itemId);
      return [for (final i in items) i.toJson()];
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
