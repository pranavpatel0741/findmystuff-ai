import 'package:flutter/foundation.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

class GooglePlacesService {
  GooglePlacesService(this.client);

  final Client client;

  Future<Iterable<GooglePlacePrediction>> searchPredictions(
    String query, {
    int minChars = 3,
  }) async {
    final q = query.trim();
    if (q.length < minChars) {
      return const Iterable<GooglePlacePrediction>.empty();
    }

    try {
      return await client.googlePlaces.search(q);
    } catch (e) {
      debugPrint('Error fetching places: $e');
      return const Iterable<GooglePlacePrediction>.empty();
    }
  }

  Future<GooglePlaceDetails?> getDetailsSafe(String placeId) async {
    try {
      return await client.googlePlaces.getDetails(placeId);
    } catch (e) {
      debugPrint('Error fetching place details: $e');
      return null;
    }
  }
}
