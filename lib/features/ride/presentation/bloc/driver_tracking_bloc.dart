import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/domain/services/trip_eta.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';

/// Follows the driver assigned to the ride: their card and where they are.
class DriverTrackingBloc
    extends Bloc<DriverTrackingEvent, DriverTrackingState> {
  DriverTrackingBloc(
    this._getDriverProfile,
    this._watchDriverLocation,
    this._etaEstimator,
    this._getRoute,
  ) : super(const DriverTrackingState()) {
    on<DriverTrackingStarted>(_onStarted, transformer: restartable());
    on<DriverTrackingApproachRequested>(
      _onApproachRequested,
      transformer: droppable(),
    );
  }

  final GetDriverProfile _getDriverProfile;
  final WatchDriverLocation _watchDriverLocation;
  final PickupEtaEstimator _etaEstimator;
  final GetRoute _getRoute;

  var _approachRequested = false;
  late DriverTrackingStarted _started;

  Future<void> _onStarted(
    DriverTrackingStarted event,
    Emitter<DriverTrackingState> emit,
  ) async {
    _started = event;
    _approachRequested = false;
    if (event.loadProfile) {
      emit(const DriverTrackingState());
      final result = await _getDriverProfile(event.driverId);
      emit(switch (result) {
        Ok(:final value?) => state.copyWith(
          profileStatus: DriverProfileStatus.ready,
          profile: value,
        ),
        _ => state.copyWith(profileStatus: DriverProfileStatus.unavailable),
      });
    }
    await emit.forEach<Result<DriverLocation?>>(
      _watchDriverLocation(event.driverId),
      onData: (result) => switch (result) {
        Ok(value: final location?) => _located(location, state.approach),
        Ok() => state.copyWith(clearLocation: true),
        Err(:final failure) => state.copyWith(
          location: state.location,
          locationFailure: failure,
        ),
      },
    );
  }

  /// Time to the pickup follows the approach road once it is known, and is a
  /// straight-line estimate until then.
  DriverTrackingState _located(
    DriverLocation location,
    TripRoute? approach,
  ) {
    final event = _started;
    if (!_approachRequested) {
      _approachRequested = true;
      add(
        DriverTrackingApproachRequested(
          from: location.position,
          to: event.pickup,
        ),
      );
    }
    final toPickup = _toPickup(approach, location.position, event);
    return state.copyWith(
      location: location,
      pickupEta: toPickup.remaining,
      toPickup: toPickup,
      toDropoff: TripEta.along(event.tripRoute, location.position),
    );
  }

  RouteProgress _toPickup(
    TripRoute? approach,
    Coordinates position,
    DriverTrackingStarted event,
  ) => approach != null
      ? TripEta.along(approach, position)
      : RouteProgress(
          fraction: 0,
          remainingMeters: GeoMath.distanceMeters(position, event.pickup),
          remaining: _etaEstimator.etaFor(
            from: position,
            to: event.pickup,
            type: event.rideType,
          ),
        );

  Future<void> _onApproachRequested(
    DriverTrackingApproachRequested event,
    Emitter<DriverTrackingState> emit,
  ) async {
    final result = await _getRoute(RouteParams(from: event.from, to: event.to));
    if (result case Ok(:final value?)) {
      final location = state.location;
      final toPickup = location == null
          ? null
          : TripEta.along(value, location.position);
      emit(
        state.copyWith(
          approach: value,
          pickupEta: toPickup?.remaining,
          toPickup: toPickup,
        ),
      );
    }
  }
}
