import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// [empty] means no ride has the requested id.
enum RideViewStatus { initial, loading, success, empty, failure }

enum RideActionStatus { idle, submitting, failure }

/// The ride on screen. The trip UI renders from `ride.status`.
final class RideState extends Equatable {
  const RideState({
    this.status = RideViewStatus.initial,
    this.ride,
    this.failure,
    this.action = RideActionStatus.idle,
    this.actionFailure,
    this.retriedRideId,
  });

  final RideViewStatus status;
  final Ride? ride;
  final Failure? failure;
  final RideActionStatus action;
  final Failure? actionFailure;
  final String? retriedRideId;

  /// Omitting [failure] clears it. [clearRide] drops the ride.
  RideState copyWith({
    RideViewStatus? status,
    Ride? ride,
    bool clearRide = false,
    Failure? failure,
    RideActionStatus? action,
    Failure? actionFailure,
    String? retriedRideId,
    bool clearRetriedRideId = false,
  }) => RideState(
    status: status ?? this.status,
    ride: clearRide ? null : (ride ?? this.ride),
    failure: failure,
    action: action ?? this.action,
    actionFailure: action == null ? this.actionFailure : actionFailure,
    retriedRideId: clearRetriedRideId
        ? null
        : (retriedRideId ?? this.retriedRideId),
  );

  @override
  List<Object?> get props => [
    status,
    ride,
    failure,
    action,
    actionFailure,
    retriedRideId,
  ];
}
