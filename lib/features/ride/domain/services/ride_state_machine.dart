import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// Allowed lifecycle moves; terminal statuses cannot change.
abstract final class RideStateMachine {
  static const _allowed = <RideStatus, Set<RideStatus>>{
    RideStatus.requested: {
      RideStatus.accepted,
      RideStatus.cancelledByRider,
      RideStatus.noDriverFound,
    },
    RideStatus.accepted: {
      RideStatus.driverArriving,
      RideStatus.cancelledByRider,
      RideStatus.cancelledByDriver,
    },
    RideStatus.driverArriving: {
      RideStatus.driverArrived,
      RideStatus.cancelledByRider,
      RideStatus.cancelledByDriver,
    },
    RideStatus.driverArrived: {
      RideStatus.inProgress,
      RideStatus.cancelledByRider,
      RideStatus.cancelledByDriver,
    },
    RideStatus.inProgress: {RideStatus.completed},
  };

  static bool canTransition(RideStatus from, RideStatus to) =>
      _allowed[from]?.contains(to) ?? false;
}
