import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:reminiss/config.dart';
import 'package:reminiss/src/map/data/models/location_model.dart';

class LocationService {
  const LocationService._();

  static Future<Position> getCurrentPosition() async {
    // Ask for permission
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    // Get location
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  static Future<String> getLocationFromLatLng({
    required double longitude,
    required double latitude,
  }) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      final place = placemarks[0];

      print('Place => $place');

      final address = (place.locality != null && place.locality!.isNotEmpty)
          ? '${place.locality}, ${place.country}'
          : place.country ?? '';
      return address;
    } catch (e) {
      return 'Address not available';
    }
  }

  Future<String> getReadablePlaceFromMapbox(double lat, double lng) async {
    final url =
        'https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json'
        '?access_token=$mapboxApiKey'
        '&types=country,region,postcode,district,place,locality,neighborhood,address'
        '&limit=1';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('MapBox Api Data => $data');
      if (data['features'] != null && (data['features'] as List).isNotEmpty ) {
        return data['features'][0]['place_name'] as String;
      }
    }
    return 'Unknown place';
  }

  static Future<LocationModel> reverseGeocode(
    double longitude,
    double latitude,
  ) async {
    try {
      final url =
          'https://api.mapbox.com/geocoding/v5/mapbox.places/$longitude,$latitude.json'
          '?access_token=$mapboxApiKey'
          '&types=place,locality,neighborhood,address';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final features = data['features'] as List;

        if (features.isNotEmpty) {
          final feature = features.first;
          return LocationModel(
            longitude: longitude,
            latitude: latitude,
            place: feature['place_name'] as String?,
          );
        }
      }
    } catch (e) {
      print('Reverse geocoding error: $e');
    }

    return LocationModel(
      longitude: longitude,
      latitude: latitude,
      place: 'Selected Location',
    );
  }
}
