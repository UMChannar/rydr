import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

/// The ride as its driver sees it. The trip UI renders from `ride.status`.
/// [RideViewStatus.empty] means no ride has the requested id.
final class DriverTripState extends Equatable {
  const DriverTripState({
    this.status = RideViewStatus.initial,
    this.ride,
    this.failure,
    this.action = RideActionStatus.idle,
    this.actionFailure,
    this.actionFailureId = 0,
    this.payout,
  });

  final RideViewStatus status;
  final Ride? ride;
  final Failure? failure;
  final RideActionStatus action;
  final Failure? actionFailure;

  /// Counts action failures, so a repeat of the same failure is still news
  /// to the screen.
  final int actionFailureId;

  /// How the fare splits; set once the ride is completed.
  final DriverPayout? payout;

  /// Omitting [failure] clears it. [clearRide] drops the ride.
  DriverTripState copyWith({
    RideViewStatus? status,
    Ride? ride,
    bool clearRide = false,
    Failure? failure,
    RideActionStatus? action,
    Failure? actionFailure,
    int? actionFailureId,
    DriverPayout? payout,
  }) => DriverTripState(
    status: status ?? this.status,
    ride: clearRide ? null : (ride ?? this.ride),
    failure: failure,
    action: action ?? this.action,
    actionFailure: action == null ? this.actionFailure : actionFailure,
    actionFailureId: actionFailureId ?? this.actionFailureId,
    payout: payout ?? this.payout,
  );

  @override
  List<Object?> get props => [
    status,
    ride,
    failure,
    action,
    actionFailure,
    actionFailureId,
    payout,
  ];
}
