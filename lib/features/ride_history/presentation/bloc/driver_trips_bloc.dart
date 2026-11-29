import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';
import 'package:rydr/features/ride_history/domain/services/driver_trips_filter.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_state.dart';

/// Follows a driver's finished trips and applies the All / Completed /
/// Cancelled filter.
class DriverTripsBloc extends Bloc<DriverTripsEvent, DriverTripsState> {
  DriverTripsBloc(this._watchTrips, this._clock)
    : super(const DriverTripsState()) {
    on<DriverTripsSubscriptionRequested>(
      _onSubscribed,
      transformer: restartable(),
    );
    on<DriverTripsRetryRequested>(_onRetry);
    on<DriverTripsFilterSelected>(_onFilterSelected);
  }

  final WatchDriverTrips _watchTrips;
  final Clock _clock;

  String? _driverId;

  /// Re-adding the subscription is what cancels the old stream: `restartable`
  /// only cancels handlers of the same event type.
  void _onRetry(
    DriverTripsRetryRequested event,
    Emitter<DriverTripsState> emit,
  ) {
    if (_driverId case final id?) add(DriverTripsSubscriptionRequested(id));
  }

  Future<void> _onSubscribed(
    DriverTripsSubscriptionRequested event,
    Emitter<DriverTripsState> emit,
  ) async {
    _driverId = event.driverId;
    emit(state.copyWith(status: DriverTripsStatus.loading));
    await emit.forEach<Result<List<Ride>>>(
      _watchTrips(event.driverId),
      onData: (result) => switch (result) {
        Ok(:final value) => _withTrips(value),
        Err(:final failure) => state.copyWith(
          status: DriverTripsStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  void _onFilterSelected(
    DriverTripsFilterSelected event,
    Emitter<DriverTripsState> emit,
  ) {
    if (state.status == DriverTripsStatus.success ||
        state.status == DriverTripsStatus.empty) {
      emit(_view(state.copyWith(filter: event.filter)));
    } else {
      emit(state.copyWith(filter: event.filter));
    }
  }

  DriverTripsState _withTrips(List<Ride> trips) => _view(
    state.copyWith(all: trips, nowLocal: _clock.now().toLocal()),
  );

  DriverTripsState _view(DriverTripsState next) => next.copyWith(
    status: DriverTripsFilter.apply(next.all, next.filter).isEmpty
        ? DriverTripsStatus.empty
        : DriverTripsStatus.success,
  );
}
