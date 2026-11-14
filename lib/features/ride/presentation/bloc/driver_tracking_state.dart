import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';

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
  });

  final DriverProfileStatus profileStatus;
  final DriverPublicProfile? profile;

  /// The last known position; kept when the stream later fails.
  final DriverLocation? location;
  final Failure? locationFailure;

  /// Straight-line estimate from [location] to the pickup; null without a
  /// location.
  final Duration? pickupEta;

  /// Omitting [locationFailure] clears it. [clearLocation] drops the location
  /// and the estimate that came from it.
  DriverTrackingState copyWith({
    DriverProfileStatus? profileStatus,
    DriverPublicProfile? profile,
    DriverLocation? location,
    bool clearLocation = false,
    Failure? locationFailure,
    Duration? pickupEta,
  }) => DriverTrackingState(
    profileStatus: profileStatus ?? this.profileStatus,
    profile: profile ?? this.profile,
    location: clearLocation ? null : (location ?? this.location),
    locationFailure: locationFailure,
    pickupEta: clearLocation ? null : (pickupEta ?? this.pickupEta),
  );

  @override
  List<Object?> get props => [
    profileStatus,
    profile,
    location,
    locationFailure,
    pickupEta,
  ];

  /// Omits the profile and location on purpose: they are personal data.
  @override
  String toString() => 'DriverTrackingState(${profileStatus.name})';
}
