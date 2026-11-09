import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';

/// Follows one ride by its id. Null means no such ride.
class WatchRide implements StreamUseCase<Ride?, String> {
  const WatchRide(this._repository);

  final RideRepository _repository;

  @override
  Stream<Result<Ride?>> call(String params) => _repository.watchRide(params);
}
