import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../services/agent_access.dart';
import '../services/rate_limit.dart';

/// Address suggestions for the profile form, through the server so the
/// Maps key never reaches the browser.
class GooglePlacesEndpoint extends Endpoint {
  // Signed-in people only: each call spends the Maps API key.
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  /// Lookups per person: plenty for typing an address, not for a loop.
  static final limit = RateLimit(30, const Duration(minutes: 1));

  static const maxInputLength = 200;
  static const timeout = Duration(seconds: 10);

  /// The Maps key, once the caller is within [limit]. Google's own error
  /// text is logged, never sent back.
  static String _key(Session session) {
    final apiKey = session.serverpod.getPassword('googleMapsApiKey');
    if (apiKey == null) {
      throw Exception('Address search isn’t set up on this server.');
    }
    if (!limit.allow(session.authenticated!.userIdentifier)) {
      throw Exception('Too many address lookups. Try again in a minute.');
    }
    return apiKey;
  }

  static Never _failed(Session session, String what, String detail) {
    session.log('Google Places $what failed: $detail', level: LogLevel.warning);
    throw Exception('Address search isn’t available right now.');
  }

  Future<List<GooglePlacePrediction>> search(
    Session session,
    String input,
  ) async {
    if (input.trim().isEmpty || input.length > maxInputLength) return [];
    final apiKey = _key(session);

    final url = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      {
        'input': input,
        'key': apiKey,
      },
    );

    final response = await http.get(url).timeout(timeout);

    if (response.statusCode != 200) {
      _failed(session, 'search', 'HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 'OK' && data['status'] != 'ZERO_RESULTS') {
      _failed(session, 'search', '${data['status']} ${data['error_message']}');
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
    if (placeId.isEmpty || placeId.length > maxInputLength) {
      throw Exception('That place isn’t known.');
    }
    final apiKey = _key(session);

    final url = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/details/json',
      {
        'place_id': placeId,
        'key': apiKey,
        'fields': 'formatted_address,address_components,geometry',
      },
    );

    final response = await http.get(url).timeout(timeout);

    if (response.statusCode != 200) {
      _failed(session, 'details', 'HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (data['status'] != 'OK') {
      _failed(session, 'details', '${data['status']} ${data['error_message']}');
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

    // Some places have no locality: a postal town or sublocality instead.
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
