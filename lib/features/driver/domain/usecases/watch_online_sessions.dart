import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions_params.dart';

/// Follows the stretches a driver was online, for the earnings screens.
class WatchOnlineSessions
    implements StreamUseCase<List<OnlineSession>, WatchOnlineSessionsParams> {
  const WatchOnlineSessions(this._repository);

  final DriverAvailabilityRepository _repository;

  @override
  Stream<Result<List<OnlineSession>>> call(WatchOnlineSessionsParams params) =>
      _repository.watchOnlineSessions(params.driverId, since: params.since);
}
