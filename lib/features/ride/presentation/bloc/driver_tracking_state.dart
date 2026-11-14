import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';

/// [unavailable] covers an unknown driver and a failed lookup alike: the UI
/// shows the fallback card either way.
enum DriverProfileStatus { loading, ready, unavailable }

/// The assigned driver as the rider sees them.
final class DriverTrackingState extends Equatable {
  const DriverTrackingState({
    this.profileStatus = DriverProfileStatus.loading,
    this.profile,
    this.location,
    this.locationFailure,
    this.pickupEta,
    this.approach,
    this.toPickup,
    this.toDropoff,
  });

  final DriverProfileStatus profileStatus;
  final DriverPublicProfile? profile;

  /// The last known position; kept when the stream later fails.
  final DriverLocation? location;
  final Failure? locationFailure;

  /// Time from [location] to the pickup: measured along [approach] once it is
  /// known, a straight-line estimate before; null without a location.
  final Duration? pickupEta;

  /// The road from the driver's first position to the pickup; null until it
  /// loads, and for good when no route can be found.
  final TripRoute? approach;

  /// How far [location] is from the pickup: measured along [approach] once it
  /// is known, a straight line before (with no progress fraction); null
  /// without a location.
  final RouteProgress? toPickup;

  /// How far [location] is along the trip route; null without a location.
  final RouteProgress? toDropoff;

  /// Omitting [locationFailure] clears it. [clearLocation] drops the location
  /// and the estimates that came from it.
  DriverTrackingState copyWith({
    DriverProfileStatus? profileStatus,
    DriverPublicProfile? profile,
    DriverLocation? location,
    bool clearLocation = false,
    Failure? locationFailure,
    Duration? pickupEta,
    TripRoute? approach,
    RouteProgress? toPickup,
    RouteProgress? toDropoff,
  }) => DriverTrackingState(
    profileStatus: profileStatus ?? this.profileStatus,
    profile: profile ?? this.profile,
    location: clearLocation ? null : (location ?? this.location),
    locationFailure: locationFailure,
    pickupEta: clearLocation ? null : (pickupEta ?? this.pickupEta),
    approach: approach ?? this.approach,
    toPickup: clearLocation ? null : (toPickup ?? this.toPickup),
    toDropoff: clearLocation ? null : (toDropoff ?? this.toDropoff),
  );

  @override
  List<Object?> get props => [
    profileStatus,
    profile,
    location,
    locationFailure,
    pickupEta,
    approach,
    toPickup,
    toDropoff,
  ];

  /// Omits the profile and location on purpose: they are personal data.
  @override
  String toString() => 'DriverTrackingState(${profileStatus.name})';
}
