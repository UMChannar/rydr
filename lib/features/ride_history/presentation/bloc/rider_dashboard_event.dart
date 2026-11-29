import 'package:equatable/equatable.dart';

sealed class RiderDashboardEvent extends Equatable {
  const RiderDashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Start following the rider's trips.
final class RiderDashboardSubscriptionRequested extends RiderDashboardEvent {
  const RiderDashboardSubscriptionRequested(this.riderId);

  final String riderId;

  @override
  List<Object?> get props => [riderId];
}

/// Try again after a failure.
final class RiderDashboardRetryRequested extends RiderDashboardEvent {
  const RiderDashboardRetryRequested();
}
