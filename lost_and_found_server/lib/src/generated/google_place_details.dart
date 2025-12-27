/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;

abstract class GooglePlaceDetails
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GooglePlaceDetails._({
    required this.formattedAddress,
    this.city,
    this.state,
    this.country,
    this.lat,
    this.lng,
  });

  factory GooglePlaceDetails({
    required String formattedAddress,
    String? city,
    String? state,
    String? country,
    double? lat,
    double? lng,
  }) = _GooglePlaceDetailsImpl;

  factory GooglePlaceDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return GooglePlaceDetails(
      formattedAddress: jsonSerialization['formattedAddress'] as String,
      city: jsonSerialization['city'] as String?,
      state: jsonSerialization['state'] as String?,
      country: jsonSerialization['country'] as String?,
      lat: (jsonSerialization['lat'] as num?)?.toDouble(),
      lng: (jsonSerialization['lng'] as num?)?.toDouble(),
    );
  }

  String formattedAddress;

  String? city;

  String? state;

  String? country;

  double? lat;

  double? lng;

  /// Returns a shallow copy of this [GooglePlaceDetails]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GooglePlaceDetails copyWith({
    String? formattedAddress,
    String? city,
    String? state,
    String? country,
    double? lat,
    double? lng,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GooglePlaceDetails',
      'formattedAddress': formattedAddress,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GooglePlaceDetails',
      'formattedAddress': formattedAddress,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (country != null) 'country': country,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GooglePlaceDetailsImpl extends GooglePlaceDetails {
  _GooglePlaceDetailsImpl({
    required String formattedAddress,
    String? city,
    String? state,
    String? country,
    double? lat,
    double? lng,
  }) : super._(
         formattedAddress: formattedAddress,
         city: city,
         state: state,
         country: country,
         lat: lat,
         lng: lng,
       );

  /// Returns a shallow copy of this [GooglePlaceDetails]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GooglePlaceDetails copyWith({
    String? formattedAddress,
    Object? city = _Undefined,
    Object? state = _Undefined,
    Object? country = _Undefined,
    Object? lat = _Undefined,
    Object? lng = _Undefined,
  }) {
    return GooglePlaceDetails(
      formattedAddress: formattedAddress ?? this.formattedAddress,
      city: city is String? ? city : this.city,
      state: state is String? ? state : this.state,
      country: country is String? ? country : this.country,
      lat: lat is double? ? lat : this.lat,
      lng: lng is double? ? lng : this.lng,
    );
  }
}
