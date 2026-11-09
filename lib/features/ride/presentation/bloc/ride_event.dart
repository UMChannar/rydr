import 'package:equatable/equatable.dart';

sealed class RideEvent extends Equatable {
  const RideEvent();
}

/// Starts (or, after an error, restarts) following the ride [rideId].
final class RideSubscriptionRequested extends RideEvent {
  const RideSubscriptionRequested(this.rideId);

  final String rideId;

  @override
  List<Object?> get props => [rideId];
}
