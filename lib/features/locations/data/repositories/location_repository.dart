import 'dart:convert';
import 'package:rick_and_morty_location_explorer/core/api/api_client.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_model.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationRepository {
  final ApiClient _apiClient;
  static const String _cacheKey = 'cached_locations';
  static const String _lastUpdatedKey = 'last_updated';

  LocationRepository(this._apiClient);

  Future<LocationResponse> getLocations({int page = 1, String? name, String? type}) async {
    final queryParams = {
      'page': page.toString(),
      if (name != null && name.isNotEmpty) 'name': name,
      if (type != null && type.isNotEmpty) 'type': type,
    };

    try {
      final data = await _apiClient.get('/location', queryParameters: queryParams);
      final response = LocationResponse.fromJson(data, isCache: false);
      
      if (page == 1 && (name == null || name.isEmpty) && (type == null || type.isEmpty)) {
        _cacheData(data);
      }
      
      return response;
    } catch (e) {
      if (page == 1 && (name == null || name.isEmpty) && (type == null || type.isEmpty)) {
        final cachedData = await _getCachedData();
        if (cachedData != null) {
          return LocationResponse.fromJson(cachedData, isCache: true);
        }
      }
      rethrow;
    }
  }

  Future<void> _cacheData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, json.encode(data));
    await prefs.setString(_lastUpdatedKey, DateTime.now().toIso8601String());
  }

  Future<Map<String, dynamic>?> _getCachedData() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedString = prefs.getString(_cacheKey);
    if (cachedString != null) {
      return json.decode(cachedString);
    }
    return null;
  }

  Future<String?> getLastUpdated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastUpdatedKey);
  }
}
