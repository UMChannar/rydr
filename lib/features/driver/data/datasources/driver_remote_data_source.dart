import 'package:rydr/features/driver/data/models/driver_location_model.dart';

/// The `drivers` collection. Methods throw `AppException`s.
abstract interface class DriverRemoteDataSource {
  Future<void> setOnline(DriverLocationModel model);

  /// Throws a `ServerException` when the driver is not online.
  Future<void> updateLocation(DriverLocationModel model);

  Future<void> setOffline(String driverId);

  /// The driver's document on listen (null when none exists), then every
  /// change to it.
  Stream<DriverLocationModel?> watchDriver(String driverId);
}
