/// Where a ride is in its life. RideStateMachine defines the allowed moves.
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

  /// Whether the ride belongs in a trip history: finished or cancelled after
  /// a request was made, but not an unanswered one.
  bool get showsInHistory => switch (this) {
    completed || cancelledByRider || cancelledByDriver => true,
    requested ||
    accepted ||
    driverArriving ||
    driverArrived ||
    inProgress ||
    noDriverFound => false,
  };
}
