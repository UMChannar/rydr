import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';

/// Follows the driver assigned to the ride: their card and where they are.
class DriverTrackingBloc
    extends Bloc<DriverTrackingEvent, DriverTrackingState> {
  DriverTrackingBloc(
    this._getDriverProfile,
    this._watchDriverLocation,
    this._etaEstimator,
  ) : super(const DriverTrackingState()) {
    on<DriverTrackingStarted>(_onStarted, transformer: restartable());
  }

  final GetDriverProfile _getDriverProfile;
  final WatchDriverLocation _watchDriverLocation;
  final PickupEtaEstimator _etaEstimator;

  Future<void> _onStarted(
    DriverTrackingStarted event,
    Emitter<DriverTrackingState> emit,
  ) async {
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
        Ok(value: final location?) => state.copyWith(
          location: location,
          pickupEta: _etaEstimator.etaFor(
            from: location.position,
            to: event.pickup,
            type: event.rideType,
          ),
        ),
        Ok() => state.copyWith(clearLocation: true),
        Err(:final failure) => state.copyWith(
          location: state.location,
          locationFailure: failure,
        ),
      },
    );
  }
}
