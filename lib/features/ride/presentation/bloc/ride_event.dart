import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';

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

final class RideCancelRequested extends RideEvent {
  const RideCancelRequested(this.reason);
  final CancelReason reason;
  @override
  List<Object?> get props => [reason];
}

final class RideSearchTimedOut extends RideEvent {
  const RideSearchTimedOut();
  @override
  List<Object?> get props => [];
}

final class RideRetryRequested extends RideEvent {
  const RideRetryRequested();
  @override
  List<Object?> get props => [];
}
