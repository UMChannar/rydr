import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';

/// Follows the requested rides a driver could accept, oldest first.
class WatchOpenRideRequests
    implements StreamUseCase<List<Ride>, OpenRideRequestsQuery> {
  const WatchOpenRideRequests(this._repository);

  final RideRepository _repository;

  @override
  Stream<Result<List<Ride>>> call(OpenRideRequestsQuery params) =>
      _repository.watchOpenRequests(params);
}
