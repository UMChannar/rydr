import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride_params.dart';
import 'package:rydr/features/ride/domain/usecases/watch_open_ride_requests.dart';

/// Puts one open request at a time in front of an online driver, with a
/// 15 second countdown to decide. Requests are broadcast: the first driver to
/// accept wins, and a decline only hides the request from this driver.
class IncomingRequestBloc
    extends Bloc<IncomingRequestEvent, IncomingRequestState> {
  IncomingRequestBloc(this._watchRequests, this._acceptRide, this._ticker)
    : super(const IncomingRequestState()) {
    on<IncomingRequestFeedEvent>(_onFeed, transformer: restartable());
    on<IncomingRequestCountdownStarted>(
      _onCountdown,
      transformer: restartable(),
    );
    on<IncomingRequestAccepted>(_onAccepted, transformer: droppable());
    on<IncomingRequestDeclined>(_onDeclined, transformer: droppable());
    on<IncomingRequestTripEnded>(_onTripEnded);
  }

  final WatchOpenRideRequests _watchRequests;
  final AcceptRide _acceptRide;
  final Ticker _ticker;

  static final _responseSeconds = RideTimeouts.driverResponse.inSeconds;

  Future<void> _onFeed(
    IncomingRequestFeedEvent event,
    Emitter<IncomingRequestState> emit,
  ) => switch (event) {
    IncomingRequestsWatched() => _onWatched(event, emit),
    IncomingRequestsStopped() => _onStopped(emit),
  };

  Future<void> _onWatched(
    IncomingRequestsWatched event,
    Emitter<IncomingRequestState> emit,
  ) async {
    emit(
      state.copyWith(
        status: IncomingRequestStatus.watching,
        driverId: event.driverId,
        query: event.query,
        open: const [],
        clearCurrent: true,
        clearAcceptedRideId: true,
      ),
    );
    await emit.forEach<Result<List<Ride>>>(
      _watchRequests(event.query),
      onData: (result) => switch (result) {
        Ok(:final value) => _onOpenRequests(value),
        Err(:final failure) => state.copyWith(
          status: IncomingRequestStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onStopped(Emitter<IncomingRequestState> emit) async {
    emit(
      state.copyWith(
        status: IncomingRequestStatus.idle,
        open: const [],
        clearCurrent: true,
        clearAcceptedRideId: true,
      ),
    );
  }

  IncomingRequestState _onOpenRequests(List<Ride> open) {
    var next = state.copyWith(
      status: IncomingRequestStatus.watching,
      open: open,
    );
    final current = next.current;
    // Our own accept moves the ride out of the feed while it is submitting.
    if (current != null &&
        !next.isSubmitting &&
        !open.any((ride) => ride.id == current.id)) {
      next = next.copyWith(
        clearCurrent: true,
        notice: IncomingRequestNotice.unavailable,
      );
    }
    return _withNextRequest(next);
  }

  /// Puts the oldest open request this driver has not declined on screen, if
  /// none is and the driver has not accepted one, and starts its countdown.
  IncomingRequestState _withNextRequest(IncomingRequestState from) {
    if (from.current != null || from.acceptedRideId != null) return from;
    for (final ride in from.open) {
      if (from.declinedIds.contains(ride.id)) continue;
      add(IncomingRequestCountdownStarted(ride.id));
      return from.copyWith(current: ride, secondsLeft: _responseSeconds);
    }
    return from;
  }

  Future<void> _onCountdown(
    IncomingRequestCountdownStarted event,
    Emitter<IncomingRequestState> emit,
  ) async {
    await emit.forEach<int>(
      _ticker.countdown(_responseSeconds),
      onData: (seconds) => state.current?.id == event.rideId
          ? state.copyWith(secondsLeft: seconds)
          : state,
    );
    if (emit.isDone) return;
    if (state.current?.id == event.rideId && !state.isSubmitting) {
      add(IncomingRequestDeclined(timedOut: true, rideId: event.rideId));
    }
  }

  void _onDeclined(
    IncomingRequestDeclined event,
    Emitter<IncomingRequestState> emit,
  ) {
    final current = state.current;
    if (current == null || state.isSubmitting) return;
    if (event.rideId != null && event.rideId != current.id) return;
    emit(
      _withNextRequest(
        state.copyWith(
          declinedIds: {...state.declinedIds, current.id},
          clearCurrent: true,
          notice: event.timedOut ? IncomingRequestNotice.timedOut : null,
        ),
      ),
    );
  }

  void _onTripEnded(
    IncomingRequestTripEnded event,
    Emitter<IncomingRequestState> emit,
  ) {
    if (state.acceptedRideId == null) return;
    emit(_withNextRequest(state.copyWith(clearAcceptedRideId: true)));
  }

  Future<void> _onAccepted(
    IncomingRequestAccepted event,
    Emitter<IncomingRequestState> emit,
  ) async {
    final current = state.current;
    final driverId = state.driverId;
    if (current == null || driverId == null || state.isSubmitting) return;
    if (event.rideId != current.id) return;
    emit(state.copyWith(action: IncomingRequestAction.submitting));
    final result = await _acceptRide(
      AcceptRideParams(rideId: current.id, driverId: driverId),
    );
    if (emit.isDone) return;
    // The driver went offline (or back online) while the accept was in flight.
    // A feed error alone does not count: the accept still happened.
    if (state.status == IncomingRequestStatus.idle ||
        state.current?.id != current.id) {
      emit(state.copyWith(action: IncomingRequestAction.idle));
      return;
    }
    switch (result) {
      case Ok():
        emit(
          state.copyWith(
            action: IncomingRequestAction.idle,
            acceptedRideId: current.id,
            clearCurrent: true,
          ),
        );
      case Err(failure: ValidationFailure()):
        emit(
          _withNextRequest(
            state.copyWith(
              action: IncomingRequestAction.idle,
              declinedIds: {...state.declinedIds, current.id},
              clearCurrent: true,
              notice: IncomingRequestNotice.unavailable,
            ),
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            action: IncomingRequestAction.idle,
            actionFailure: failure,
          ),
        );
        // The countdown may have ended, or the feed dropped the request,
        // while the accept was in flight.
        if (state.current?.id == current.id) {
          if (!state.open.any((ride) => ride.id == current.id)) {
            emit(
              _withNextRequest(
                state.copyWith(
                  clearCurrent: true,
                  notice: IncomingRequestNotice.unavailable,
                ),
              ),
            );
          } else if (state.secondsLeft == 0) {
            add(IncomingRequestDeclined(timedOut: true, rideId: current.id));
          }
        }
    }
  }
}
