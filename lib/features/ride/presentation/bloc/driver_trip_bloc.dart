import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/domain/usecases/complete_trip.dart';
import 'package:rydr/features/ride/domain/usecases/head_to_pickup.dart';
import 'package:rydr/features/ride/domain/usecases/mark_driver_arrived.dart';
import 'package:rydr/features/ride/domain/usecases/start_trip.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

/// Follows the ride the driver accepted and moves it through the trip. It
/// sets off for the pickup by itself once, then waits for the driver to
/// confirm arrival, start and completion. Commands never replace the
/// authoritative ride: the stream does.
class DriverTripBloc extends Bloc<DriverTripEvent, DriverTripState> {
  DriverTripBloc(
    this._watchRide,
    this._headToPickup,
    this._markDriverArrived,
    this._startTrip,
    this._completeTrip,
    this._payoutCalculator,
  ) : super(const DriverTripState()) {
    on<DriverTripSubscriptionRequested>(
      _onSubscribe,
      transformer: restartable(),
    );
    on<DriverTripHeadingRequested>(_onHeading, transformer: droppable());
    on<DriverArrivalConfirmed>(
      (event, emit) => _command(
        emit,
        RideStatus.driverArriving,
        _markDriverArrived.call,
      ),
      transformer: droppable(),
    );
    on<TripStartConfirmed>(
      (event, emit) =>
          _command(emit, RideStatus.driverArrived, _startTrip.call),
      transformer: droppable(),
    );
    on<TripCompletionConfirmed>(
      (event, emit) =>
          _command(emit, RideStatus.inProgress, _completeTrip.call),
      transformer: droppable(),
    );
  }

  final WatchRide _watchRide;
  final HeadToPickup _headToPickup;
  final MarkDriverArrived _markDriverArrived;
  final StartTrip _startTrip;
  final CompleteTrip _completeTrip;
  final DriverPayoutCalculator _payoutCalculator;

  int _subscription = 0;
  bool _headingRequested = false;

  Future<void> _onSubscribe(
    DriverTripSubscriptionRequested event,
    Emitter<DriverTripState> emit,
  ) async {
    _subscription++;
    _headingRequested = false;
    emit(
      state.copyWith(
        status: RideViewStatus.loading,
        action: RideActionStatus.idle,
      ),
    );
    await emit.forEach<Result<Ride?>>(
      _watchRide(event.rideId),
      onData: (result) {
        switch (result) {
          case Ok(:final value):
            if (value?.status == RideStatus.accepted && !_headingRequested) {
              _headingRequested = true;
              add(const DriverTripHeadingRequested());
            }
            return state.copyWith(
              status: value == null
                  ? RideViewStatus.empty
                  : RideViewStatus.success,
              ride: value,
              clearRide: value == null,
              payout: value?.status == RideStatus.completed
                  ? _payoutCalculator.split(value!.fare.total)
                  : null,
            );
          case Err(:final failure):
            return state.copyWith(
              status: RideViewStatus.failure,
              failure: failure,
            );
        }
      },
    );
  }

  Future<void> _onHeading(
    DriverTripHeadingRequested event,
    Emitter<DriverTripState> emit,
  ) async {
    while (true) {
      final ride = state.ride;
      if (ride == null || ride.status != RideStatus.accepted) return;
      final subscription = _subscription;
      emit(state.copyWith(action: RideActionStatus.submitting));
      final result = await _headToPickup(ride.id);
      if (emit.isDone) return;
      if (subscription != _subscription) {
        // The ride was resubscribed while this ran, so the new subscription's
        // own request was dropped: set off again if it is still accepted.
        if (state.ride?.status == RideStatus.accepted) continue;
        return;
      }
      // Another writer moving the ride first is not a failure: the stream
      // shows where it is now.
      if (result case Err(:final failure) when failure is! ValidationFailure) {
        _headingRequested = false;
        emit(_failed(failure));
      } else {
        emit(state.copyWith(action: RideActionStatus.idle));
      }
      return;
    }
  }

  DriverTripState _failed(Failure failure) => state.copyWith(
    action: RideActionStatus.failure,
    actionFailure: failure,
    actionFailureId: state.actionFailureId + 1,
  );

  Future<void> _command(
    Emitter<DriverTripState> emit,
    RideStatus from,
    Future<Result<Ride>> Function(String rideId) run,
  ) async {
    final ride = state.ride;
    if (ride == null ||
        ride.status != from ||
        state.action == RideActionStatus.submitting) {
      return;
    }
    final subscription = _subscription;
    emit(state.copyWith(action: RideActionStatus.submitting));
    final result = await run(ride.id);
    if (subscription != _subscription || emit.isDone) return;
    emit(switch (result) {
      Ok() => state.copyWith(action: RideActionStatus.idle),
      Err(:final failure) => _failed(failure),
    });
  }
}
