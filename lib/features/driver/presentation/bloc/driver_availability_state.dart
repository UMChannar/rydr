import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

enum DriverAvailabilityStatus { offline, goingOnline, online, goingOffline }

/// Why the driver could not go online.
enum DriverLocationProblem { permissionDenied, permissionBlocked, servicesOff }

final class DriverAvailabilityState extends Equatable {
  const DriverAvailabilityState({
    this.status = DriverAvailabilityStatus.offline,
    this.driverId,
    this.rideType,
    this.position,
    this.locationProblem,
    this.failure,
  });

  final DriverAvailabilityStatus status;
  final String? driverId;
  final RideType? rideType;

  /// The latest fix while going online or online.
  final Coordinates? position;
  final DriverLocationProblem? locationProblem;
  final Failure? failure;

  bool get isOnline => status == DriverAvailabilityStatus.online;

  bool get isTransitioning =>
      status == DriverAvailabilityStatus.goingOnline ||
      status == DriverAvailabilityStatus.goingOffline;

  /// Omitting [locationProblem] or [failure] clears it, so the same problem
  /// twice in a row still reaches listeners. [clearPosition] drops the fix.
  DriverAvailabilityState copyWith({
    DriverAvailabilityStatus? status,
    String? driverId,
    RideType? rideType,
    Coordinates? position,
    bool clearPosition = false,
    DriverLocationProblem? locationProblem,
    Failure? failure,
  }) => DriverAvailabilityState(
    status: status ?? this.status,
    driverId: driverId ?? this.driverId,
    rideType: rideType ?? this.rideType,
    position: clearPosition ? null : position ?? this.position,
    locationProblem: locationProblem,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    driverId,
    rideType,
    position,
    locationProblem,
    failure,
  ];
}
