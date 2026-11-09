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
  noDriverFound;

  /// Whether the ride is over, one way or another.
  bool get isTerminal => switch (this) {
    completed || cancelledByRider || cancelledByDriver || noDriverFound => true,
    requested ||
    accepted ||
    driverArriving ||
    driverArrived ||
    inProgress => false,
  };
}
