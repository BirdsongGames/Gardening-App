import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

class LocationService {
  static const String _geoapifyApiKey = 'f29ae51e84df438eb1281e1733a1e81f'; // your key

  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }

    // FIXED: uses desiredAccuracy (compatible with ALL geolocator versions)
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 30),
    );
  }

  Future<Map<String, String>?> getLocationInfo(double lat, double lon) async {
    final url = Uri.parse('https://api.geoapify.com/v1/geocode/reverse?lat=$lat&lon=$lon&apiKey=$_geoapifyApiKey');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final properties = data['features']?[0]?['properties'] as Map<String, dynamic>?;
      return {
        'postcode': properties?['postcode']?.toString() ?? '',
        'country_code': properties?['country_code']?.toString() ?? '',
      };
    }
    return null;
  }

  Future<Map<String, double>?> getLatLonFromPostal(String postal, String countryCode) async {
    final encodedPostal = Uri.encodeComponent(postal);
    final url = Uri.parse(
      'https://api.geoapify.com/v1/geocode/search?text=$encodedPostal&type=postcode&filter=countrycode:${countryCode.toLowerCase()}&apiKey=$_geoapifyApiKey',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final feature = data['features']?[0];
      if (feature != null) {
        final coords = feature['geometry']['coordinates'] as List;
        return {'lat': coords[1] as double, 'lon': coords[0] as double};
      }
    }
    return null;
  }
}