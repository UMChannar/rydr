import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';

/// Location permission, device switch and the rider's position.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc(
    this._checkAvailability,
    this._requestPermission,
    this._watchPosition,
    this._openSettings,
  ) : super(const LocationState()) {
    on<LocationCheckRequested>(_onCheck, transformer: restartable());
    on<LocationPermissionRequested>(_onRequest, transformer: droppable());
    on<LocationSettingsRequested>(_onSettings, transformer: droppable());
    on<LocationPromptDismissed>(
      (event, emit) => emit(
        state.copyWith(promptDismissed: true, failure: state.failure),
      ),
    );
    on<LocationPromptReopened>(
      (event, emit) => emit(
        state.copyWith(promptDismissed: false, failure: state.failure),
      ),
    );
  }

  final CheckLocationAvailability _checkAvailability;
  final RequestLocationPermission _requestPermission;
  final WatchCurrentPosition _watchPosition;
  final OpenLocationSettings _openSettings;

  static LocationStatus _statusOf(LocationAvailability availability) =>
      switch (availability) {
        LocationAvailability.granted => LocationStatus.granted,
        LocationAvailability.denied => LocationStatus.denied,
        LocationAvailability.deniedForever => LocationStatus.deniedForever,
        LocationAvailability.serviceDisabled => LocationStatus.serviceDisabled,
      };

  Future<void> _onCheck(
    LocationCheckRequested event,
    Emitter<LocationState> emit,
  ) async {
    // The OS dialog pauses the app; resuming from it must not interfere.
    if (state.isRequesting) return;
    if (state.status == LocationStatus.initial ||
        state.status == LocationStatus.failure) {
      emit(state.copyWith(status: LocationStatus.checking));
    }
    switch (await _checkAvailability(const NoParams())) {
      case Err(:final failure):
        emit(state.copyWith(status: LocationStatus.failure, failure: failure));
      case Ok(value: LocationAvailability.granted):
        emit(state.copyWith(status: LocationStatus.granted));
        await emit.forEach<Result<Coordinates>>(
          _watchPosition(const NoParams()),
          onData: (result) => switch (result) {
            Ok(:final value) => state.copyWith(position: value),
            // Recovery from a stream error is via Retry or the resume check.
            Err(:final failure) => state.copyWith(
              status: LocationStatus.failure,
              failure: failure,
            ),
          },
        );
      case Ok(:final value):
        // geolocator_android only reports deniedForever from a request, and
        // the request result lands before the resume check, which would
        // downgrade it to denied.
        final keepBlocked =
            state.status == LocationStatus.deniedForever &&
            value == LocationAvailability.denied;
        emit(
          state.copyWith(
            status: keepBlocked
                ? LocationStatus.deniedForever
                : _statusOf(value),
            clearPosition: true,
          ),
        );
    }
  }

  Future<void> _onRequest(
    LocationPermissionRequested event,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(isRequesting: true));
    switch (await _requestPermission(const NoParams())) {
      case Err(:final failure):
        emit(
          state.copyWith(
            isRequesting: false,
            status: LocationStatus.failure,
            failure: failure,
          ),
        );
      case Ok(value: LocationAvailability.granted):
        emit(state.copyWith(isRequesting: false));
        add(const LocationCheckRequested());
      case Ok(:final value):
        emit(state.copyWith(isRequesting: false, status: _statusOf(value)));
    }
  }

  Future<void> _onSettings(
    LocationSettingsRequested event,
    Emitter<LocationState> emit,
  ) async {
    final result = await _openSettings(event.target);
    // Clear the last failure so an identical one is a state change again.
    emit(state.copyWith());
    switch (result) {
      case Err(:final failure):
        emit(state.copyWith(settingsFailure: failure));
      case Ok(value: false):
        emit(state.copyWith(settingsFailure: const UnexpectedFailure()));
      case Ok():
        break;
    }
  }
}
