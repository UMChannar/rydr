import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_history_repository.dart';

/// One past ride by its id. Null means no such ride.
class WatchTrip implements StreamUseCase<Ride?, String> {
  const WatchTrip(this._repository);

  final RideHistoryRepository _repository;

  @override
  Stream<Result<Ride?>> call(String params) => _repository.watchTrip(params);
}
