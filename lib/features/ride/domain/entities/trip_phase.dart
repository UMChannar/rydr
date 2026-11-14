import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// The stretches of a trip that look different on the map. Statuses in the
/// same phase share one camera framing.
enum TripPhase {
  searching,
  approach,
  arrived,
  trip,
  ended;

  static TripPhase of(RideStatus status) => switch (status) {
    RideStatus.requested => searching,
    RideStatus.accepted || RideStatus.driverArriving => approach,
    RideStatus.driverArrived => arrived,
    RideStatus.inProgress => trip,
    RideStatus.completed ||
    RideStatus.cancelledByRider ||
    RideStatus.cancelledByDriver ||
    RideStatus.noDriverFound => ended,
  };
}
