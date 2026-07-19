import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rider_ride_model.dart';
import 'commute_preference_model.dart';

class CommuteService {
  static const String baseUrl = "https://st-carpool-backend.onrender.com";
  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
        "Content-Type": "application/json",
        "Accept": "application/json",
      };

  Future<CommutePreferenceModel?> getCommutePreferences(String userId) async {
    try {
      final response = await _client.get(
        Uri.parse("$baseUrl/commute/preferences/$userId"),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        return CommutePreferenceModel.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveCommutePreferences(CommutePreferenceModel preference) async {
    try {
      final response = await _client.post(
        Uri.parse("$baseUrl/commute/preferences"),
        headers: _headers,
        body: jsonEncode(preference.toJson()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateCommutePreferences(
      CommutePreferenceModel preference) async {
    try {
      final response = await _client.patch(
        Uri.parse("$baseUrl/commute/preferences/${preference.userId}"),
        headers: _headers,
        body: jsonEncode(preference.toJson()),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<RiderRideModel>> getSuggestedRides(
      CommutePreferenceModel preference) async {
    try {
      final response = await _client.post(
        Uri.parse("$baseUrl/rides/suggestions"),
        headers: _headers,
        body: jsonEncode(preference.toJson()),
      );
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((x) => RiderRideModel.fromJson(x)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<List<RiderRideModel>> getScheduledRides(String userId) async {
    try {
      final response = await _client.get(
        Uri.parse("$baseUrl/rides/scheduled/$userId"),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data.containsKey('rides')) {
          return (data['rides'] as List)
              .map((x) => RiderRideModel.fromJson(x))
              .toList();
        }
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<bool> publishRide(RiderRideModel ride) async {
    try {
      final response = await _client.post(
        Uri.parse("$baseUrl/rides/publish"),
        headers: _headers,
        body: jsonEncode(ride.toJson()),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelRide(String rideId) async {
    try {
      final response = await _client.delete(
        Uri.parse("$baseUrl/rides/cancel/$rideId"),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
