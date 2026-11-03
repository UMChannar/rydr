import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/location_access.dart';
import 'package:rydr/core/services/location_service.dart';

/// Demo mode: permission and settings behave for real, but the rider is always
/// at [fixedPosition], so a demo anywhere in the world starts in the same city.
class DemoLocationService implements LocationService {
  const DemoLocationService(this._inner, this.fixedPosition);

  final LocationService _inner;
  final Coordinates fixedPosition;

  @override
  Future<bool> isServiceEnabled() => _inner.isServiceEnabled();

  @override
  Future<LocationAccess> checkPermission() => _inner.checkPermission();

  @override
  Future<LocationAccess> requestPermission() => _inner.requestPermission();

  @override
  Stream<Coordinates> watchPosition() => Stream.value(fixedPosition);

  @override
  Future<bool> openAppSettings() => _inner.openAppSettings();

  @override
  Future<bool> openLocationSettings() => _inner.openLocationSettings();
}
