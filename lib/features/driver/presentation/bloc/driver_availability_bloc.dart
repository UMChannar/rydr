import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/services/driver_timeouts.dart';
import 'package:rydr/features/driver/domain/services/location_publish_throttle.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';

/// Online and offline, and the position publishing while online.
class DriverAvailabilityBloc
    extends Bloc<DriverAvailabilityEvent, DriverAvailabilityState> {
  DriverAvailabilityBloc(
    this._checkAvailability,
    this._requestPermission,
    this._watchPosition,
    this._openSettings,
    this._goOnline,
    this._publishLocation,
    this._goOffline,
    this._throttle,
    this._clock,
  ) : super(const DriverAvailabilityState()) {
    on<DriverAvailabilityToggleEvent>(_onToggle, transformer: restartable());
    on<DriverLocationSettingsRequested>(_onSettings, transformer: droppable());
  }

  final CheckLocationAvailability _checkAvailability;
  final RequestLocationPermission _requestPermission;
  final WatchCurrentPosition _watchPosition;
  final OpenLocationSettings _openSettings;
  final GoOnline _goOnline;
  final PublishDriverLocation _publishLocation;
  final GoOffline _goOffline;
  final LocationPublishThrottle _throttle;
  final Clock _clock;

  // Restartable handlers outlive their cancellation until their awaits end, so
  // a superseded online request must not undo the newer one's write.
  var _onlineGeneration = 0;

  Future<void> _onToggle(
    DriverAvailabilityToggleEvent event,
    Emitter<DriverAvailabilityState> emit,
  ) => switch (event) {
    DriverOnlineRequested() => _onOnline(event, emit),
    DriverOfflineRequested() => _onOffline(emit),
  };

  Future<void> _onOnline(
    DriverOnlineRequested event,
    Emitter<DriverAvailabilityState> emit,
  ) async {
    final driverId = event.driverId;
    final generation = ++_onlineGeneration;
    emit(
      state.copyWith(
        status: DriverAvailabilityStatus.goingOnline,
        driverId: driverId,
        rideType: event.rideType,
        clearPosition: true,
      ),
    );
    switch (await _resolveLocationProblem()) {
      case Err(:final failure):
        emit(
          state.copyWith(
            status: DriverAvailabilityStatus.offline,
            failure: failure,
          ),
        );
        return;
      case Ok(value: final problem?):
        emit(
          state.copyWith(
            status: DriverAvailabilityStatus.offline,
            locationProblem: problem,
          ),
        );
        return;
      case Ok():
        break;
    }

    // One subscription serves the first fix and the stream after it, so no
    // fix is lost or published twice.
    final fixes = StreamIterator(_watchPosition(const NoParams()));
    try {
      final first = await _nextFix(fixes);
      final Coordinates origin;
      switch (first) {
        case Err(:final failure):
          emit(
            state.copyWith(
              status: DriverAvailabilityStatus.offline,
              failure: failure,
            ),
          );
          return;
        case Ok(:final value):
          origin = value;
      }
      if (emit.isDone) return;

      var lastPublished = origin;
      var lastPublishedAt = _clock.now();
      final started = await _goOnline(
        DriverLocation(
          driverId: driverId,
          rideType: event.rideType,
          position: origin,
          bearing: 0,
        ),
      );
      if (started case Err(:final failure)) {
        emit(
          state.copyWith(
            status: DriverAvailabilityStatus.offline,
            failure: failure,
          ),
        );
        return;
      }
      if (emit.isDone) {
        // Cancelled while the write was in flight: undo it, unless a newer
        // online request has taken over.
        if (generation == _onlineGeneration) unawaited(_goOffline(driverId));
        return;
      }
      emit(
        state.copyWith(
          status: DriverAvailabilityStatus.online,
          position: origin,
        ),
      );

      Future<DriverAvailabilityState> publishIfDue(
        Result<Coordinates> result,
      ) async {
        // A position error keeps the driver online with the last fix.
        if (result is! Ok<Coordinates>) return state;
        final next = result.value;
        final now = _clock.now();
        if (_throttle.shouldPublish(
          last: lastPublished,
          lastAt: lastPublishedAt,
          next: next,
          now: now,
        )) {
          final published = await _publishLocation(
            DriverLocation(
              driverId: driverId,
              rideType: event.rideType,
              position: next,
              bearing: GeoMath.bearingDegrees(lastPublished, next),
            ),
          );
          // A failed publish is logged by the repository; the next fix retries.
          if (published is Ok<void>) {
            lastPublished = next;
            lastPublishedAt = now;
          }
        }
        return state.copyWith(position: next);
      }

      await emit.forEach<DriverAvailabilityState>(
        _remainingFixes(fixes).asyncMap(publishIfDue),
        onData: (next) => next,
        onError: (_, _) => state,
      );
    } finally {
      await fixes.cancel();
    }
  }

  Future<void> _onOffline(Emitter<DriverAvailabilityState> emit) async {
    final driverId = state.driverId;
    if (driverId == null) return;
    emit(state.copyWith(status: DriverAvailabilityStatus.goingOffline));
    final result = await _goOffline(driverId);
    emit(
      state.copyWith(
        status: DriverAvailabilityStatus.offline,
        clearPosition: true,
        failure: result is Err<void> ? result.failure : null,
      ),
    );
  }

  Future<void> _onSettings(
    DriverLocationSettingsRequested event,
    Emitter<DriverAvailabilityState> emit,
  ) async {
    final result = await _openSettings(event.target);
    // Clear the last failure so an identical one is a state change again.
    emit(state.copyWith());
    switch (result) {
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
      case Ok(value: false):
        emit(state.copyWith(failure: const UnexpectedFailure()));
      case Ok():
        break;
    }
  }

  /// Ok(null) means location is available.
  Future<Result<DriverLocationProblem?>> _resolveLocationProblem() async {
    var checked = await _checkAvailability(const NoParams());
    if (checked case Ok(value: LocationAvailability.denied)) {
      checked = await _requestPermission(const NoParams());
    }
    return switch (checked) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok(switch (value) {
        LocationAvailability.granted => null,
        LocationAvailability.denied => DriverLocationProblem.permissionDenied,
        LocationAvailability.deniedForever =>
          DriverLocationProblem.permissionBlocked,
        LocationAvailability.serviceDisabled =>
          DriverLocationProblem.servicesOff,
      }),
    };
  }

  Future<Result<Coordinates>> _nextFix(
    StreamIterator<Result<Coordinates>> fixes,
  ) async {
    final hasFix = await fixes.moveNext().timeout(
      DriverTimeouts.firstFix,
      onTimeout: () => false,
    );
    return hasFix
        ? fixes.current
        : const Err<Coordinates>(
            UnexpectedFailure("Couldn't get your location. Try again."),
          );
  }

  Stream<Result<Coordinates>> _remainingFixes(
    StreamIterator<Result<Coordinates>> fixes,
  ) async* {
    while (await fixes.moveNext()) {
      yield fixes.current;
    }
  }

  @override
  Future<void> close() {
    final driverId = state.driverId;
    if (state.isOnline && driverId != null) unawaited(_goOffline(driverId));
    return super.close();
  }
}
