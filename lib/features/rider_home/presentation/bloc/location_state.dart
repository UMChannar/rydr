import 'package:equatable/equatable.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';

enum LocationStatus {
  initial,
  checking,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  failure,
}

/// Which screen the rider home shows for a [LocationState].
enum LocationScreenMode {
  loading,
  failure,
  askPermission,
  permissionBlocked,
  servicesOff,
  map,
}

final class LocationState extends Equatable {
  const LocationState({
    this.status = LocationStatus.initial,
    this.position,
    this.promptDismissed = false,
    this.isRequesting = false,
    this.failure,
    this.settingsFailure,
  });

  final LocationStatus status;
  final Coordinates? position;

  /// The rider chose to continue without location.
  final bool promptDismissed;

  /// The system permission dialog is open.
  final bool isRequesting;
  final Failure? failure;
  final Failure? settingsFailure;

  bool get hasFix => position != null;

  /// Where the map is centred: the rider, or the default city.
  Coordinates get anchor => position ?? AppConstants.defaultMapCenter;

  bool get showFindingLocation => status == LocationStatus.granted && !hasFix;

  bool get showLocationOff => switch (status) {
    LocationStatus.denied ||
    LocationStatus.deniedForever ||
    LocationStatus.serviceDisabled => true,
    _ => false,
  };

  LocationScreenMode get screenMode => switch (status) {
    LocationStatus.initial ||
    LocationStatus.checking => LocationScreenMode.loading,
    LocationStatus.failure => LocationScreenMode.failure,
    LocationStatus.granted => LocationScreenMode.map,
    _ when promptDismissed => LocationScreenMode.map,
    LocationStatus.denied => LocationScreenMode.askPermission,
    LocationStatus.deniedForever => LocationScreenMode.permissionBlocked,
    LocationStatus.serviceDisabled => LocationScreenMode.servicesOff,
  };

  /// Omitting [failure] or [settingsFailure] clears it. Emitting the same
  /// failure twice in a row still needs a cleared state in between to reach
  /// listeners. [clearPosition] drops the fix.
  LocationState copyWith({
    LocationStatus? status,
    Coordinates? position,
    bool clearPosition = false,
    bool? promptDismissed,
    bool? isRequesting,
    Failure? failure,
    Failure? settingsFailure,
  }) => LocationState(
    status: status ?? this.status,
    position: clearPosition ? null : (position ?? this.position),
    promptDismissed: promptDismissed ?? this.promptDismissed,
    isRequesting: isRequesting ?? this.isRequesting,
    failure: failure,
    settingsFailure: settingsFailure,
  );

  @override
  List<Object?> get props => [
    status,
    position,
    promptDismissed,
    isRequesting,
    failure,
    settingsFailure,
  ];
}
