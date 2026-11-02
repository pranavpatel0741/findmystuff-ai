import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../services/agent_access.dart';

class GooglePlacesEndpoint extends Endpoint {
  // Signed-in people only: each call spends the Maps API key.
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  // You should store this in your passwords.yaml or environment variables
  // For now, we will read it from the session or config, but let's assume
  // it's passed or stored in server config.
  // Ideally: session.serverpod.getPassword('googleMapsApiKey')

  Future<List<GooglePlacePrediction>> search(
    Session session,
    String input,
  ) async {
    final apiKey = session.serverpod.getPassword('googleMapsApiKey');
    if (apiKey == null) {
      throw Exception('Google Maps API key not configured on server');
    }

    final url = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      {
        'input': input,
        'key': apiKey,
        // Add other parameters like 'types', 'components' if needed
      },
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch places: ${response.body}');
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 'OK' && data['status'] != 'ZERO_RESULTS') {
      throw Exception(
        'Google Places API Error: ${data['status']} - ${data['error_message']}',
      );
    }

    final predictions = (data['predictions'] as List).map((p) {
      return GooglePlacePrediction(
        description: p['description'],
        placeId: p['place_id'],
      );
    }).toList();

    return predictions;
  }

  Future<GooglePlaceDetails> getDetails(Session session, String placeId) async {
    final apiKey = session.serverpod.getPassword('googleMapsApiKey');
    if (apiKey == null) {
      throw Exception('Google Maps API key not configured on server');
    }

    final url = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/details/json',
      {
        'place_id': placeId,
        'key': apiKey,
        'fields': 'formatted_address,address_components,geometry',
      },
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch place details: ${response.body}');
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 'OK') {
      throw Exception(
        'Google Places API Error: ${data['status']} - ${data['error_message']}',
      );
    }

    final result = data['result'];
    final components = result['address_components'] as List;

    String? city;
    String? state;
    String? country;

    for (var c in components) {
      final types = (c['types'] as List).cast<String>();
      if (types.contains('locality')) {
        city = c['long_name'];
      } else if (types.contains('administrative_area_level_1')) {
        state = c['long_name'];
      } else if (types.contains('country')) {
        country = c['long_name'];
      }
    }

    // Fallback for city if locality is missing (e.g. some places use postal_town or sublocality)
    if (city == null) {
      for (var c in components) {
        final types = (c['types'] as List).cast<String>();
        if (types.contains('postal_town') || types.contains('sublocality')) {
          city = c['long_name'];
          break;
        }
      }
    }

    return GooglePlaceDetails(
      formattedAddress: result['formatted_address'],
      city: city,
      state: state,
      country: country,
      lat: result['geometry']?['location']?['lat'],
      lng: result['geometry']?['location']?['lng'],
    );
  }
}
