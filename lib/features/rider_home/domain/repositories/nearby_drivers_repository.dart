import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

abstract interface class NearbyDriversRepository {
  /// Online drivers around [center], updated live.
  Stream<Result<List<NearbyDriver>>> watchNearbyDrivers(Coordinates center);
}
