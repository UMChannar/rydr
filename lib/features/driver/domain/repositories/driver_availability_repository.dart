import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';

abstract interface class DriverAvailabilityRepository {
  /// Marks the driver online at [location].
  Future<Result<void>> goOnline(DriverLocation location);

  /// Updates the position of a driver who is already online.
  Future<Result<void>> publishLocation(DriverLocation location);

  Future<Result<void>> goOffline(String driverId);

  /// Where the driver is, on listen and after every change. Null when the
  /// driver has no location document.
  Stream<Result<DriverLocation?>> watchLocation(String driverId);
}
