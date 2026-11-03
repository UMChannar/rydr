import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/location_access.dart';

abstract interface class LocationService {
  Future<bool> isServiceEnabled();

  Future<LocationAccess> checkPermission();

  /// Shows the system permission dialog when the OS still allows it.
  Future<LocationAccess> requestPermission();

  /// Emits the current position, then every meaningful move.
  Stream<Coordinates> watchPosition();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}
