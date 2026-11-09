import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// [empty] means no ride has the requested id.
enum RideViewStatus { initial, loading, success, empty, failure }

/// The ride on screen. The trip UI renders from `ride.status`.
final class RideState extends Equatable {
  const RideState({
    this.status = RideViewStatus.initial,
    this.ride,
    this.failure,
  });

  final RideViewStatus status;
  final Ride? ride;
  final Failure? failure;

  /// Omitting [failure] clears it. [clearRide] drops the ride.
  RideState copyWith({
    RideViewStatus? status,
    Ride? ride,
    bool clearRide = false,
    Failure? failure,
  }) => RideState(
    status: status ?? this.status,
    ride: clearRide ? null : (ride ?? this.ride),
    failure: failure,
  );

  @override
  List<Object?> get props => [status, ride, failure];
}
