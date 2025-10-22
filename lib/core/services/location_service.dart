import 'package:geolocator/geolocator.dart';
import '../models/city.dart';
import '../repositories/city_repository.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check current permission status
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  // ...existing code...
  /// Get current position - improved with timeout, retries and fallback
  Future<Position> getCurrentPosition() async {
    // Try to get a fresh GPS fix with timeout, then fallback to last known
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          // on Android you can also set forceAndroidLocationManager: true via getCurrentPosition params if needed
        ),
      ).timeout(const Duration(seconds: 15));

      print(
        'Current (fresh) position: ${position.latitude}, ${position.longitude}, accuracy: ${position.accuracy}',
      );
      return position;
    } catch (e) {
      print('getCurrentPosition fresh failed: $e — trying last known position');
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        print(
          'Using lastKnownPosition: ${last.latitude}, ${last.longitude}, accuracy: ${last.accuracy}',
        );
        return last;
      }
      // rethrow so caller can handle (or keep returning a default if that's desired)
      rethrow;
    }
  }

  /// Find the nearest city from user's current location
  Future<City?> findNearestCity(
    CityRepository cityRepository, {
    double maxDistanceKm = 50.0,
  }) async {
    try {
      final position = await getCurrentPosition();
      print(
        'Finding nearest city for position: ${position.latitude}, ${position.longitude}',
      );

      // Use local calculation for reliability
      final cities = await cityRepository.getCities();
      if (cities.isEmpty) {
        print('No cities available');
        return null;
      }

      print('Calculating distances for ${cities.length} cities...');

      City? nearest;
      double? minDistance;

      for (final city in cities) {
        if (city.latitude != null && city.longitude != null) {
          // Use Geolocator's distanceBetween for accurate calculation
          final distanceMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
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
          '✓ Nearest city: ${nearest.name} at ${minDistance!.toStringAsFixed(2)} km',
        );
      } else {
        print('✗ No city found within $maxDistanceKm km radius');
      }

      return nearest;
    } catch (e) {
      print('Error finding nearest city: $e');
      return null;
    }
  }
  // ...existing code...

  /// Check if user is within any city's boundaries (rough check)
  Future<bool> isUserInKnownCity(CityRepository cityRepository) async {
    final nearestCity = await findNearestCity(cityRepository);
    return nearestCity != null;
  }

  /// Open app settings for location permissions
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  /// Open location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
