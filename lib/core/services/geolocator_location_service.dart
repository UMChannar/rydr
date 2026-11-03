import 'package:geolocator/geolocator.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/location_access.dart';
import 'package:rydr/core/services/location_service.dart';

/// The only place that talks to the geolocator plugin. Plugin errors are
/// rethrown so the use cases can map them to failures.
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  @override
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationAccess> checkPermission() async =>
      _map(await Geolocator.checkPermission());

  @override
  Future<LocationAccess> requestPermission() async =>
      _map(await Geolocator.requestPermission());

  @override
  Stream<Coordinates> watchPosition() => Geolocator.getPositionStream(
    locationSettings: _settings,
  ).map((position) => Coordinates(position.latitude, position.longitude));

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  static LocationAccess _map(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.whileInUse ||
        LocationPermission.always => LocationAccess.granted,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationAccess.denied,
      };
}
