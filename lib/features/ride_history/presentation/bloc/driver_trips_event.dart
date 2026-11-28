import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';

sealed class DriverTripsEvent extends Equatable {
  const DriverTripsEvent();

  @override
  List<Object?> get props => [];
}

/// Start following the driver's trips.
final class DriverTripsSubscriptionRequested extends DriverTripsEvent {
  const DriverTripsSubscriptionRequested(this.driverId);

  final String driverId;

  @override
  List<Object?> get props => [driverId];
}

/// Try again after a failure.
final class DriverTripsRetryRequested extends DriverTripsEvent {
  const DriverTripsRetryRequested();
}

final class DriverTripsFilterSelected extends DriverTripsEvent {
  const DriverTripsFilterSelected(this.filter);

  final TripFilter filter;

  @override
  List<Object?> get props => [filter];
}
