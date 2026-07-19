import 'package:dio/dio.dart';

import '../constants/ola_maps_constants.dart';

class ReverseGeocodeService {
  final Dio _dio = Dio();

  Future<String> getAddress({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.olamaps.io/places/v1/reverse-geocode',
        queryParameters: {
          'lat': latitude,
          'lng': longitude,
          'api_key': OlaMapsConstants.apiKey,
        },
      );

      return response.data.toString();
    } catch (e) {
      throw Exception('Reverse geocoding failed: $e');
    }
  }
}