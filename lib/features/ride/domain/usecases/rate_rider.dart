import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider_params.dart';

class RateRider implements UseCase<void, RateRiderParams> {
  const RateRider(this._repository);
  final RideRepository _repository;

  @override
  Future<Result<void>> call(RateRiderParams params) =>
      _repository.rateRider(params);
}
