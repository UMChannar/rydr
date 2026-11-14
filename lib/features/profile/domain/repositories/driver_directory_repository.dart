import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';

abstract interface class DriverDirectoryRepository {
  /// The public card of a driver. Null when the directory does not know them.
  Future<Result<DriverPublicProfile?>> getDriver(String driverId);
}
