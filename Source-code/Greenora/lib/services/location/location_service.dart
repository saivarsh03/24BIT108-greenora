import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Outcome statuses returned when requesting the user's current position.
enum LocationStatus {
  granted,
  serviceDisabled,
  denied,
  deniedForever,
  error,
}

/// Typed result for a current-location lookup.
class LocationLookupResult {
  const LocationLookupResult({
    required this.status,
    this.position,
    this.message,
  });

  final LocationStatus status;
  final LatLng? position;
  final String? message;

  bool get isSuccess => status == LocationStatus.granted && position != null;
}

/// Abstraction over platform geolocation APIs for easy testing & mocking.
abstract class LocationService {
  Future<LocationLookupResult> getCurrentLocation();

  Future<void> openAppSettings() async {}

  Future<void> openLocationSettings() async {}
}

/// Default [LocationService] backed by `geolocator`.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<LocationLookupResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationLookupResult(
          status: LocationStatus.serviceDisabled,
          message:
              'Location services are turned off. Showing sample coordinates.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationLookupResult(
            status: LocationStatus.denied,
            message:
                'Location permission denied. You can still browse sample gardens.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationLookupResult(
          status: LocationStatus.deniedForever,
          message:
              'Location permission is permanently denied. Enable it in Settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );

      return LocationLookupResult(
        status: LocationStatus.granted,
        position: LatLng(position.latitude, position.longitude),
      );
    } catch (_) {
      return const LocationLookupResult(
        status: LocationStatus.error,
        message: 'Unable to determine your location right now.',
      );
    }
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);
