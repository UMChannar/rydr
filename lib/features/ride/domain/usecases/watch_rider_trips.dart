import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_history_repository.dart';

/// The rides a rider requested, newest first.
class WatchRiderTrips implements StreamUseCase<List<Ride>, String> {
  const WatchRiderTrips(this._repository);

  final RideHistoryRepository _repository;

  @override
  Stream<Result<List<Ride>>> call(String params) =>
      _repository.watchRiderTrips(params);
}
