import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_rider_trips.dart';
import 'package:rydr/features/ride_history/domain/services/rider_spend_calculator.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_state.dart';

/// Follows a rider's trips and sums up the last 30 days. The figures are
/// recomputed on every emission; there is no open session to keep ticking.
class RiderDashboardBloc
    extends Bloc<RiderDashboardEvent, RiderDashboardState> {
  RiderDashboardBloc(this._watchTrips, this._calculator, this._clock)
    : super(const RiderDashboardState()) {
    on<RiderDashboardSubscriptionRequested>(
      _onSubscribed,
      transformer: restartable(),
    );
    on<RiderDashboardRetryRequested>(_onRetry, transformer: droppable());
  }

  final WatchRiderTrips _watchTrips;
  final RiderSpendCalculator _calculator;
  final Clock _clock;

  String? _riderId;

  /// Re-adding the subscription is what cancels the old stream: `restartable`
  /// only cancels handlers of the same event type.
  void _onRetry(
    RiderDashboardRetryRequested event,
    Emitter<RiderDashboardState> emit,
  ) {
    if (_riderId case final id?) add(RiderDashboardSubscriptionRequested(id));
  }

  Future<void> _onSubscribed(
    RiderDashboardSubscriptionRequested event,
    Emitter<RiderDashboardState> emit,
  ) async {
    _riderId = event.riderId;
    emit(state.copyWith(status: RiderDashboardStatus.loading));
    await emit.forEach<Result<List<Ride>>>(
      _watchTrips(event.riderId),
      onData: (result) => switch (result) {
        Ok(:final value) => _summarized(value),
        Err(:final failure) => state.copyWith(
          status: RiderDashboardStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  RiderDashboardState _summarized(List<Ride> rides) {
    final summary = _calculator.summarize(rides, now: _clock.now());
    return state.copyWith(
      status: summary.trips == 0
          ? RiderDashboardStatus.empty
          : RiderDashboardStatus.success,
      summary: summary,
    );
  }
}
