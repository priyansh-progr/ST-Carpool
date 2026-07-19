import 'dart:convert';
import 'dart:developer';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ola_maps_service.dart';

class LocationSuggestionService {
  static const String _recentKey = 'recent_searches_key';
  static const String _savedKey = 'saved_addresses_key';
  static const String _favoritesKey = 'favorites_key';

  final OlaMapsService _olaService = OlaMapsService();

  // --- DETERMINISTIC REPEATABLE UNIQUE ID PARSER ---
  String _getUniqueId(Map<String, dynamic> location) {
    if (location['place_id'] != null &&
        location['place_id'].toString().isNotEmpty) {
      return "pid_${location['place_id']}";
    }
    if (location['id'] != null && location['id'].toString().isNotEmpty) {
      return "id_${location['id']}";
    }

    final double? lat = location['lat'] is num
        ? (location['lat'] as num).toDouble()
        : double.tryParse(location['lat']?.toString() ?? '');
    final double? lng = location['lng'] is num
        ? (location['lng'] as num).toDouble()
        : double.tryParse(location['lng']?.toString() ?? '');
    if (lat != null && lng != null) {
      return "coords_${lat.toStringAsFixed(5)}_${lng.toStringAsFixed(5)}";
    }

    final String desc =
        location['description']?.toString().trim().toLowerCase() ?? '';
    return "desc_$desc";
  }

  // --- TIMEOUT-SAFE SILENT GPS & REVERSE GEOCODE SYSTEM ---
  Future<Map<String, dynamic>?> getCurrentLocationWithAddress() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
    } else if (permission == LocationPermission.deniedForever) {
      return null;
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 12));

      final Map<String, dynamic>? geocodeData =
          await _olaService.getReverseGeocoding(
        position.latitude,
        position.longitude,
      );

      String readableAddress = "Current Location";

      if (geocodeData != null &&
          geocodeData['results'] != null &&
          (geocodeData['results'] as List).isNotEmpty) {
        final firstResult = geocodeData['results'][0];
        readableAddress = firstResult['formatted_address'] ??
            firstResult['name'] ??
            readableAddress;
      }

      return {
        "description": readableAddress,
        "name": "Current Location",
        "lat": position.latitude,
        "lng": position.longitude,
        "is_gps": true
      };
    } catch (e) {
      log("GPS System Error: $e");
      return null;
    }
  }

  // --- RECENT SEARCHES STORAGE ---
  Future<List<Map<String, dynamic>>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_recentKey);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(json.decode(data));
  }

  Future<void> saveToRecent(Map<String, dynamic> location) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> recents = await getRecentSearches();
    final String incomingId = _getUniqueId(location);

    recents.removeWhere((item) => _getUniqueId(item) == incomingId);
    recents.insert(0, location);

    if (recents.length > 10) {
      recents = recents.sublist(0, 10);
    }
    await prefs.setString(_recentKey, json.encode(recents));
  }

  Future<void> deleteRecentSearch(Map<String, dynamic> location) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> recents = await getRecentSearches();
    final String targetId = _getUniqueId(location);

    recents.removeWhere((item) => _getUniqueId(item) == targetId);
    await prefs.setString(_recentKey, json.encode(recents));
  }

  Future<void> clearAllRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
  }

  // --- SAVED ADDRESSES STORAGE (HOME / OFFICE / OTHER) ---
  Future<Map<String, dynamic>> getSavedAddresses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_savedKey);
    if (data == null) return {"Home": null, "Office": null, "Other": null};
    return Map<String, dynamic>.from(json.decode(data));
  }

  Future<void> updateSavedAddress(
      String type, Map<String, dynamic>? location) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedAddresses();
    saved[type] = location;
    await prefs.setString(_savedKey, json.encode(saved));
  }

  Future<void> deleteSavedAddress(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await getSavedAddresses();
    saved[type] = null;
    await prefs.setString(_savedKey, json.encode(saved));
  }

  // --- FAVORITES STORAGE ---
  Future<List<Map<String, dynamic>>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_favoritesKey);
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(json.decode(data));
  }

  Future<void> toggleFavorite(Map<String, dynamic> location) async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> favorites = await getFavorites();
    final String targetId = _getUniqueId(location);

    bool exists = favorites.any((item) => _getUniqueId(item) == targetId);
    if (exists) {
      favorites.removeWhere((item) => _getUniqueId(item) == targetId);
    } else {
      favorites.add(location);
    }
    await prefs.setString(_favoritesKey, json.encode(favorites));
  }
}
