import 'dart:async';

import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/datasources/rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/repositories/cache_first_refresh.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_history_repository.dart';

class RideHistoryRepositoryImpl implements RideHistoryRepository {
  const RideHistoryRepositoryImpl({
    required this._remote,
    required this._local,
    required this._logger,
  });

  final RideRemoteDataSource _remote;
  final RidesCacheLocalDataSource _local;
  final AppLogger _logger;

  @override
  Stream<Result<List<Ride>>> watchRiderTrips(String riderId) =>
      _cacheFirst<List<RideModel>, List<Ride>>(
        local: () => _local.watchRiderRides(riderId),
        isEmpty: (rows) => rows.isEmpty,
        toValue: _entities,
        emptyValue: const [],
        refresh: (out) async {
          final rides = await _remote.fetchRiderHistory(riderId);
          if (!out.isActive()) return;
          out.markFresh();
          await _local.replaceRiderRides(riderId, rides);
        },
      );

  @override
  Stream<Result<List<Ride>>> watchDriverTrips(String driverId) =>
      _cacheFirst<List<RideModel>, List<Ride>>(
        local: () => _local.watchDriverRides(driverId),
        isEmpty: (rows) => rows.isEmpty,
        toValue: _entities,
        emptyValue: const [],
        refresh: (out) async {
          final rides = await _remote.fetchDriverHistory(driverId);
          if (!out.isActive()) return;
          out.markFresh();
          await _local.replaceDriverRides(driverId, rides);
        },
      );

  @override
  Stream<Result<Ride?>> watchTrip(String rideId) =>
      _cacheFirst<RideModel?, Ride?>(
        local: () => _local.watchRide(rideId),
        isEmpty: (row) => row == null,
        toValue: (row) => row?.toEntity(),
        emptyValue: null,
        refresh: (out) async {
          final ride = await _remote.getRide(rideId);
          if (!out.isActive()) return;
          if (ride == null) {
            out.settle();
          } else if (ride.status.showsInHistory) {
            out.markFresh();
            await _local.upsert(ride);
          } else {
            // Still active: shown as it is, but never cached as history.
            out.markFresh();
            out.emit(ride.toEntity());
          }
        },
      );

  static List<Ride> _entities(List<RideModel> rows) => [
    for (final row in rows) row.toEntity(),
  ];

  /// Emits the cached value at once when there is one, then refreshes from the
  /// backend, which rewrites the cache and so re-emits. While the cache is
  /// empty nothing is emitted until the backend answers, so an empty state
  /// never flashes. A failed refresh keeps the cached value and is only
  /// logged; with nothing cached it is emitted as an [Err].
  Stream<Result<R>> _cacheFirst<L, R>({
    required Stream<L> Function() local,
    required bool Function(L) isEmpty,
    required R Function(L) toValue,
    required R emptyValue,
    required Future<void> Function(CacheFirstRefresh<R> out) refresh,
  }) {
    late final StreamController<Result<R>> controller;
    StreamSubscription<L>? sub;
    L? latest;
    var hasLatest = false;
    var fresh = false;
    var started = false;
    var cancelled = false;
    Failure? refreshFailure;

    void add(Result<R> result) {
      if (!controller.isClosed) controller.add(result);
    }

    bool cacheEmpty() => !hasLatest || isEmpty(latest as L);

    void publish() {
      if (!hasLatest) return;
      final value = latest as L;
      if (!isEmpty(value)) {
        add(Ok(toValue(value)));
      } else if (fresh) {
        add(Ok(emptyValue));
      } else if (refreshFailure != null) {
        add(Err(refreshFailure!));
      }
    }

    final out = CacheFirstRefresh<R>(
      markFresh: () => fresh = true,
      settle: () {
        fresh = true;
        if (cacheEmpty()) publish();
      },
      emit: (value) => add(Ok(value)),
      isActive: () => !cancelled,
    );

    Future<void> startRefresh() async {
      try {
        await refresh(out);
      } catch (e, st) {
        // Logged either way; only shown when there is nothing cached. Not
        // fresh: a failed cache write must not read as "no rides" later.
        fresh = false;
        refreshFailure = mapErrorToFailure(e, st, logger: _logger);
        if (cacheEmpty()) add(Err(refreshFailure!));
      }
    }

    void begin() {
      if (started) return;
      started = true;
      unawaited(startRefresh());
    }

    controller = StreamController<Result<R>>(
      onListen: () {
        sub = local().listen(
          (value) {
            latest = value;
            hasLatest = true;
            publish();
            begin();
          },
          onError: (Object e, StackTrace st) {
            add(Err(mapErrorToFailure(e, st, logger: _logger)));
            begin();
          },
          onDone: () {
            if (!controller.isClosed) unawaited(controller.close());
          },
        );
      },
      onCancel: () {
        cancelled = true;
        return sub?.cancel();
      },
    );
    return controller.stream;
  }
}
