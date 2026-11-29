import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver_params.dart';

class RateDriver implements UseCase<Ride, RateDriverParams> {
  const RateDriver(this._repository);
  final RideRepository _repository;

  @override
  Future<Result<Ride>> call(RateDriverParams params) =>
      _repository.rateDriver(params);
}
