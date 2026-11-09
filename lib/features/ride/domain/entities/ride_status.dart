/// Where a ride is in its life. Which moves between them are allowed comes
/// with the RideStateMachine.
enum RideStatus {
  requested,
  accepted,
  driverArriving,
  driverArrived,
  inProgress,
  completed,
  cancelledByRider,
  cancelledByDriver,
  noDriverFound,
}
