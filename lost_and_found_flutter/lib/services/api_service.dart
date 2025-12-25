import 'package:image_picker/image_picker.dart';

/// API Service - Interface for backend communication
/// Backend team will replace with real Serverpod client
class ApiService {
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Report a lost item
  Future<Map<String, dynamic>> reportLostItem({
    required String title,
    required String category,
    required String description,
    required String location,
    required DateTime dateLostFound,
    required List<XFile> photos,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Mock response - backend will implement real upload
    return {
      'success': true,
      'itemId': DateTime.now().millisecondsSinceEpoch,
      'message': 'Item reported successfully',
    };
  }

  /// Report a found item
  Future<Map<String, dynamic>> reportFoundItem({
    required String title,
    required String category,
    required String description,
    required String location,
    required DateTime dateLostFound,
    required List<XFile> photos,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    
    return {
      'success': true,
      'itemId': DateTime.now().millisecondsSinceEpoch,
      'message': 'Item reported successfully',
    };
  }

  /// Search for items
  Future<List<Map<String, dynamic>>> searchItems({
    String? query,
    String? category,
    String? location,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock data
    return List.generate(5, (index) => {
      'id': index,
      'title': 'Sample Item ${index + 1}',
      'category': category ?? 'Electronics',
      'location': location ?? 'Library',
      'date': DateTime.now().subtract(Duration(days: index)).toIso8601String(),
      'photoUrl': null,
      'status': index == 0 ? 'active' : 'claimed',
      'description': 'This is a sample item description',
    });
  }

  /// Get my reports
  Future<List<Map<String, dynamic>>> getMyReports() async {
    await Future.delayed(const Duration(seconds: 1));
    
    return List.generate(3, (index) => {
      'id': index,
      'type': index % 2 == 0 ? 'lost' : 'found',
      'title': index % 2 == 0 ? 'My Lost Item' : 'My Found Item',
      'category': 'Electronics',
      'location': 'Library',
      'date': DateTime.now().subtract(Duration(days: index)).toIso8601String(),
      'photoUrl': null,
      'status': ['active', 'claimed', 'matched'][index % 3],
      'description': 'Item description',
    });
  }

  /// Get item details
  Future<Map<String, dynamic>> getItemDetails(int itemId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    return {
      'id': itemId,
      'title': 'Sample Item',
      'category': 'Electronics',
      'description': 'Detailed description of the item with all features...',
      'location': 'Library - 2nd Floor',
      'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      'photoUrls': [
        // Mock photo URLs - backend will provide real URLs
      ],
      'status': 'active',
      'contactInfo': 'Contact via app',
    };
  }

  /// Create a claim
  Future<Map<String, dynamic>> createClaim({
    required int itemId,
    required String notes,
    List<XFile>? photos,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    
    return {
      'success': true,
      'claimId': DateTime.now().millisecondsSinceEpoch,
      'message': 'Claim submitted successfully',
    };
  }
}