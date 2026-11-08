import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/services/trip_length_rule.dart';
import 'package:rydr/features/booking/domain/usecases/get_ride_quote.dart';
import 'package:rydr/features/booking/domain/usecases/ride_quote_params.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// Prices the trip draft per ride type. Scoped next to the BookingBloc: it
/// reads the draft through [RideOptionsTripChanged] and owns the selected ride
/// type, which the later confirm step will use.
class RideOptionsBloc extends Bloc<RideOptionsEvent, RideOptionsState> {
  RideOptionsBloc(this._getRideQuote) : super(const RideOptionsState()) {
    on<RideOptionsTripChanged>(_onTripChanged, transformer: sequential());
    on<RideOptionsRetried>(_onRetried, transformer: sequential());
    on<RideOptionsTypeSelected>(_onTypeSelected);
    on<RideOptionsQuoteReceived>(_onQuoteReceived);
  }

  /// How far a pickup that follows GPS must move before the trip is quoted
  /// again.
  static const double refetchMeters = 200;

  final GetRideQuote _getRideQuote;

  Coordinates? _pickup;
  Coordinates? _dropoff;
  bool _followsGps = true;

  /// What the latest quote request was made for.
  Coordinates? _quotedPickup;
  Coordinates? _quotedDropoff;
  bool _quotedFollowsGps = true;

  int _requestId = 0;

  void _onTripChanged(
    RideOptionsTripChanged event,
    Emitter<RideOptionsState> emit,
  ) {
    _pickup = event.pickup;
    _dropoff = event.dropoff;
    _followsGps = event.pickupFollowsGps;
    final pickup = event.pickup;
    final dropoff = event.dropoff;
    if (pickup == null || dropoff == null) {
      // Drop any request in flight: its answer is for a trip that is gone.
      _requestId++;
      _quotedPickup = null;
      _quotedDropoff = null;
      emit(
        state.copyWith(
          status: RideOptionsStatus.initial,
          clearQuote: true,
          selectedType: dropoff == null ? RideType.economy : null,
        ),
      );
      return;
    }
    if (_needsNewQuote(pickup, dropoff, event.pickupFollowsGps)) {
      _requestQuote(pickup, dropoff, emit);
    }
  }

  void _onRetried(RideOptionsRetried event, Emitter<RideOptionsState> emit) {
    final pickup = _pickup;
    final dropoff = _dropoff;
    if (pickup == null || dropoff == null) return;
    _requestQuote(pickup, dropoff, emit);
  }

  void _onTypeSelected(
    RideOptionsTypeSelected event,
    Emitter<RideOptionsState> emit,
  ) => emit(state.copyWith(selectedType: event.type));

  void _onQuoteReceived(
    RideOptionsQuoteReceived event,
    Emitter<RideOptionsState> emit,
  ) {
    if (event.requestId != _requestId) return;
    switch (event.result) {
      case Ok(:final value):
        emit(
          value == null
              ? state.copyWith(
                  status: RideOptionsStatus.empty,
                  clearQuote: true,
                  emptyReason: RideOptionsEmptyReason.noRoute,
                )
              : state.copyWith(status: RideOptionsStatus.success, quote: value),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: RideOptionsStatus.failure,
            clearQuote: true,
            failure: failure,
          ),
        );
    }
  }

  bool _needsNewQuote(Coordinates pickup, Coordinates dropoff, bool follows) {
    final quotedPickup = _quotedPickup;
    if (quotedPickup == null || dropoff != _quotedDropoff) return true;
    if (follows != _quotedFollowsGps) return true;
    return follows
        ? GeoMath.distanceMeters(quotedPickup, pickup) >= refetchMeters
        : pickup != quotedPickup;
  }

  void _requestQuote(
    Coordinates pickup,
    Coordinates dropoff,
    Emitter<RideOptionsState> emit,
  ) {
    // A GPS pickup that drifted keeps the old quote on screen while the new
    // one loads; any other change starts from the skeleton.
    final keep =
        state.quote != null &&
        dropoff == _quotedDropoff &&
        _quotedFollowsGps &&
        _followsGps;
    // The request runs outside the handler, so a later trip change cannot
    // cancel it; its answer comes back as an event and stale ones are dropped.
    final id = ++_requestId;
    if (TripLengthRule.isTooShort(pickup, dropoff)) {
      _quotedPickup = null;
      _quotedDropoff = null;
      emit(
        state.copyWith(
          status: RideOptionsStatus.empty,
          emptyReason: RideOptionsEmptyReason.tooClose,
          clearQuote: true,
        ),
      );
      return;
    }
    _quotedPickup = pickup;
    _quotedDropoff = dropoff;
    _quotedFollowsGps = _followsGps;
    emit(state.copyWith(status: RideOptionsStatus.loading, clearQuote: !keep));
    unawaited(
      _getRideQuote(RideQuoteParams(pickup: pickup, dropoff: dropoff)).then(
        (result) {
          if (!isClosed) add(RideOptionsQuoteReceived(id, result));
        },
        onError: (Object e, StackTrace s) {
          if (isClosed) return;
          addError(e, s);
          add(RideOptionsQuoteReceived(id, const Err(UnexpectedFailure())));
        },
      ),
    );
  }
}
