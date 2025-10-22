import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/city.dart';
import '../services/supabase_service.dart';

class CityRepository {
  final SupabaseClient _client = SupabaseService.client;

  // Get all cities
  Future<List<City>> getCities() async {
    try {
      final response = await _client
          .from('cities')
          .select()
          .order('name', ascending: true);

      return (response as List).map((json) => City.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch cities: $e');
    }
  }

  // Get city by ID
  Future<City?> getCityById(int id) async {
    try {
      final response =
          await _client.from('cities').select().eq('id', id).single();

      return City.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch city: $e');
    }
  }

  // Get city by name
  Future<City?> getCityByName(String name) async {
    try {
      final response =
          await _client.from('cities').select().ilike('name', name).single();

      return City.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // Search cities
  Future<List<City>> searchCities(String query) async {
    try {
      final response = await _client
          .from('cities')
          .select()
          .or('name.ilike.%$query%,country.ilike.%$query%')
          .order('name', ascending: true)
          .limit(20);

      return (response as List).map((json) => City.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to search cities: $e');
    }
  }

  // Get cities by country
  Future<List<City>> getCitiesByCountry(String country) async {
    try {
      final response = await _client
          .from('cities')
          .select()
          .eq('country', country)
          .order('name', ascending: true);

      return (response as List).map((json) => City.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch cities by country: $e');
    }
  }

  // Get cities with deals (cities that have restaurants with active deals)
  Future<List<City>> getCitiesWithDeals() async {
    try {
      final response = await _client.rpc('get_cities_with_deals');

      return (response as List).map((json) => City.fromJson(json)).toList();
    } catch (e) {
      // Fallback to getting all cities if function doesn't exist
      return getCities();
    }
  }

  // Get nearest city by coordinates
  Future<City?> getNearestCity({
    required double latitude,
    required double longitude,
    double maxDistanceKm = 50.0, // Increased from 1.0 to 50.0 km
  }) async {
    try {
      final response = await _client.rpc(
        'get_nearest_city',
        params: {
          'lat': latitude,
          'lng': longitude,
          'max_distance_km': maxDistanceKm,
        },
      );

      if (response != null && response is Map<String, dynamic>) {
        return City.fromJson(response);
      }
      return null;
    } catch (e) {
      print('RPC get_nearest_city failed: $e, using local fallback');
      // Fallback to simple query if function doesn't exist
      final cities = await getCities();
      if (cities.isEmpty) {
        print('No cities available');
        return null;
      }

      print('Calculating distances for ${cities.length} cities...');

      // Simple distance calculation fallback using Geolocator
      City? nearest;
      double? minDistance;

      for (final city in cities) {
        if (city.latitude != null && city.longitude != null) {
          // Use Geolocator's distanceBetween which is more reliable
          final distanceMeters = Geolocator.distanceBetween(
            latitude,
            longitude,
            city.latitude!,
            city.longitude!,
          );
          final distanceKm = distanceMeters / 1000.0;

          print(
            'City "${city.name}" at (${city.latitude}, ${city.longitude}): ${distanceKm.toStringAsFixed(2)} km',
          );

          if (distanceKm <= maxDistanceKm &&
              (minDistance == null || distanceKm < minDistance)) {
            minDistance = distanceKm;
            nearest = city;
          }
        }
      }

      if (nearest != null) {
        print(
          'Nearest city: ${nearest.name} at ${minDistance!.toStringAsFixed(2)} km',
        );
      } else {
        print('No city found within $maxDistanceKm km radius');
      }

      return nearest;
    }
  }

  // Helper method to fetch all city records as maps (for LocationService compatibility)
  Future<List<Map<String, dynamic>>> fetchCityRecords() async {
    try {
      final response = await _client
          .from('cities')
          .select()
          .order('name', ascending: true);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to fetch city records: $e');
    }
  }
}
