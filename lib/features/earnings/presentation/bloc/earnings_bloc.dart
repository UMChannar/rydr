import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/local_days.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions_params.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/earnings/domain/services/earnings_calculator.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';

/// Follows a driver's trips and online sessions and turns them into the
/// earnings figures. The numbers are recomputed on every change and once a
/// minute, so an open session keeps counting.
class EarningsBloc extends Bloc<EarningsEvent, EarningsState> {
  EarningsBloc(
    this._watchTrips,
    this._watchSessions,
    this._calculator,
    this._clock,
    this._ticker,
  ) : super(const EarningsState()) {
    on<EarningsSubscriptionRequested>(
      _onSubscribed,
      transformer: restartable(),
    );
    on<EarningsRefreshRequested>(_onRefresh);
    on<EarningsPeriodSelected>(
      (event, emit) => emit(state.copyWith(period: event.period)),
    );
  }

  static const _recentTripCount = 2;
  static const _tick = Duration(minutes: 1);

  final WatchDriverTrips _watchTrips;
  final WatchOnlineSessions _watchSessions;
  final EarningsCalculator _calculator;
  final Clock _clock;
  final Ticker _ticker;

  String? _driverId;
  List<Ride>? _trips;
  List<OnlineSession>? _sessions;
  Failure? _tripsFailure;
  Failure? _sessionsFailure;

  /// Restarting the subscription is what cancels the old streams: `restartable`
  /// only cancels handlers of the same event type.
  void _onRefresh(EarningsRefreshRequested event, Emitter<EarningsState> emit) {
    if (_driverId case final id?) add(EarningsSubscriptionRequested(id));
  }

  Future<void> _onSubscribed(
    EarningsSubscriptionRequested event,
    Emitter<EarningsState> emit,
  ) async {
    if (_driverId != event.driverId) {
      _trips = null;
      _sessions = null;
    }
    _driverId = event.driverId;
    // A refresh keeps showing the last numbers instead of flashing a loader.
    if (!state.hasData) {
      emit(state.copyWith(status: EarningsStatus.loading));
    }
    final since = LocalDays.window(
      EarningsCalculator.weekDays,
      nowLocal: _clock.now().toLocal(),
    ).start;
    await Future.wait([
      emit.forEach<Result<List<Ride>>>(
        _watchTrips(event.driverId),
        onData: (result) {
          switch (result) {
            case Ok(:final value):
              _trips = value;
              _tripsFailure = null;
            case Err(:final failure):
              _tripsFailure = failure;
          }
          return _recompute();
        },
      ),
      emit.forEach<Result<List<OnlineSession>>>(
        _watchSessions(
          WatchOnlineSessionsParams(driverId: event.driverId, since: since),
        ),
        onData: (result) {
          switch (result) {
            case Ok(:final value):
              _sessions = value;
              _sessionsFailure = null;
            case Err(:final failure):
              _sessionsFailure = failure;
          }
          return _recompute();
        },
      ),
      emit.forEach<void>(_ticker.every(_tick), onData: (_) => _recompute()),
    ]);
  }

  EarningsState _recompute() {
    final failure = _tripsFailure ?? _sessionsFailure;
    final trips = _trips;
    if (failure != null) {
      return state.copyWith(status: EarningsStatus.failure, failure: failure);
    }
    if (trips == null) return state;
    final now = _clock.now();
    final sessions = _sessions ?? const <OnlineSession>[];
    EarningsSummary summary(EarningsPeriod period) => _calculator.summarize(
      trips: trips,
      sessions: sessions,
      period: period,
      now: now,
    );
    final week = summary(EarningsPeriod.last7Days);
    final rating = _calculator.averageRating(trips);
    return state.copyWith(
      status: week.trips == 0 ? EarningsStatus.empty : EarningsStatus.success,
      today: summary(EarningsPeriod.today),
      week: week,
      daily: _calculator.daily(trips: trips, now: now),
      rating: rating,
      clearRating: rating == null,
      recentTrips: [
        for (final trip in trips)
          if (trip.status == RideStatus.completed) trip,
      ].take(_recentTripCount).toList(),
    );
  }
}
