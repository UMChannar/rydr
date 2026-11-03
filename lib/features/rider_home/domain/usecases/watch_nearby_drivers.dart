import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/repositories/nearby_drivers_repository.dart';

class WatchNearbyDrivers
    implements StreamUseCase<List<NearbyDriver>, Coordinates> {
  const WatchNearbyDrivers(this._repository);

  final NearbyDriversRepository _repository;

  @override
  Stream<Result<List<NearbyDriver>>> call(Coordinates params) =>
      _repository.watchNearbyDrivers(params);
}
