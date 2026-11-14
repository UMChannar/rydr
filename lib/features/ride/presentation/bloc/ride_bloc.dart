import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';
import 'package:rydr/features/ride/domain/usecases/cancel_ride.dart';
import 'package:rydr/features/ride/domain/usecases/expire_ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

/// Follows the ride stream; commands never replace its authoritative ride.
class RideBloc extends Bloc<RideEvent, RideState> {
  RideBloc(
    this._watchRide,
    this._cancelRide,
    this._expireRideRequest,
    this._requestRide,
    this._clock,
  ) : super(const RideState()) {
    on<RideSubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<RideCancelRequested>(_onCancel, transformer: droppable());
    on<RideSearchTimedOut>(_onTimeout, transformer: droppable());
    on<RideRetryRequested>(_onRetry, transformer: droppable());
  }

  final WatchRide _watchRide;
  final CancelRide _cancelRide;
  final ExpireRideRequest _expireRideRequest;
  final RequestRide _requestRide;
  final Clock _clock;
  Timer? _searchTimer;
  String? _timedRideId;
  int _subscription = 0;

  void _cancelTimer() {
    _searchTimer?.cancel();
    _searchTimer = null;
    _timedRideId = null;
  }

  void _syncTimer(Ride? ride) {
    if (ride == null || ride.status != RideStatus.requested) {
      _cancelTimer();
      return;
    }
    if (_timedRideId == ride.id) return;
    _cancelTimer();
    _timedRideId = ride.id;
    final remaining = ride.requestedAt
        .add(RideTimeouts.driverSearch)
        .difference(_clock.now());
    _searchTimer = Timer(remaining.isNegative ? Duration.zero : remaining, () {
      if (!isClosed) add(const RideSearchTimedOut());
    });
  }

  Future<void> _onSubscribe(
    RideSubscriptionRequested event,
    Emitter<RideState> emit,
  ) async {
    _cancelTimer();
    _subscription++;
    emit(
      state.copyWith(
        status: RideViewStatus.loading,
        action: RideActionStatus.idle,
        clearRetriedRideId: true,
      ),
    );
    await emit.forEach<Result<Ride?>>(
      _watchRide(event.rideId),
      onData: (result) {
        switch (result) {
          case Ok(:final value):
            _syncTimer(value);
            return state.copyWith(
              status: value == null
                  ? RideViewStatus.empty
                  : RideViewStatus.success,
              ride: value,
              clearRide: value == null,
            );
          case Err(:final failure):
            _cancelTimer();
            return state.copyWith(
              status: RideViewStatus.failure,
              failure: failure,
            );
        }
      },
    );
  }

  Future<void> _onCancel(
    RideCancelRequested event,
    Emitter<RideState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null || state.action == RideActionStatus.submitting) return;
    final subscription = _subscription;
    emit(state.copyWith(action: RideActionStatus.submitting));
    final result = await _cancelRide(
      CancelRideParams(rideId: ride.id, reason: event.reason),
    );
    if (subscription != _subscription) return;
    emit(switch (result) {
      Ok() => state.copyWith(action: RideActionStatus.idle),
      Err(:final failure) => state.copyWith(
        action: RideActionStatus.failure,
        actionFailure: failure,
      ),
    });
  }

  Future<void> _onTimeout(
    RideSearchTimedOut event,
    Emitter<RideState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null || ride.status != RideStatus.requested) return;
    final subscription = _subscription;
    final result = await _expireRideRequest(ride.id);
    if (subscription != _subscription) return;
    if (result case Err(:final failure) when failure is! ValidationFailure) {
      emit(
        state.copyWith(
          action: RideActionStatus.failure,
          actionFailure: failure,
        ),
      );
    }
  }

  Future<void> _onRetry(
    RideRetryRequested event,
    Emitter<RideState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null ||
        ride.status != RideStatus.noDriverFound ||
        state.action == RideActionStatus.submitting) {
      return;
    }
    final subscription = _subscription;
    emit(
      state.copyWith(
        action: RideActionStatus.submitting,
        clearRetriedRideId: true,
      ),
    );
    final result = await _requestRide(
      RideRequest(
        riderId: ride.riderId,
        pickup: ride.pickup,
        dropoff: ride.dropoff,
        rideType: ride.rideType,
        route: ride.route,
        fare: ride.fare,
        paymentMethod: ride.paymentMethod,
      ),
    );
    if (subscription != _subscription) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        action: RideActionStatus.idle,
        retriedRideId: value.id,
      ),
      Err(:final failure) => state.copyWith(
        action: RideActionStatus.failure,
        actionFailure: failure,
      ),
    });
  }

  @override
  Future<void> close() {
    _cancelTimer();
    return super.close();
  }
}
