import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/data/datasources/simulated_history_seeder.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/ride/domain/services/ride_state_machine.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';
import 'package:uuid/uuid.dart';

import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/datasources/already_rated_exception.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';

/// Stands in for the `rides` collection until the Firebase swap. Rides live in
/// memory as document maps, so every read goes through [RideModel.fromMap]
/// the way a Firestore snapshot would. Registered as a singleton: the screen
/// that creates a ride and the one that watches it share the same store.
class SimulatedRideRemoteDataSource implements RideRemoteDataSource {
  SimulatedRideRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.dispatch,
    this.tripDriver,
    this.acceptDelay = const Duration(seconds: 5),
    this.clock = const SystemClock(),
    this.requestFactory,
    this.firstRequestDelay = const Duration(seconds: 4),
    this.requestInterval = const Duration(seconds: 20),
    this.maxOpenGenerated = 3,
    this.newId = _uuidV4,
    this.historySeeder,
  });

  static String _uuidV4() => const Uuid().v4();

  final Duration latency;

  /// Picks the simulated driver who accepts each new ride; none means rides
  /// stay `requested`.
  final SimulatedDriverDispatch? dispatch;

  /// Drives the accepted ride in demo mode; none means a ride stays
  /// `accepted`.
  final SimulatedTripDriver? tripDriver;

  /// How long after creation the simulated driver accepts.
  final Duration acceptDelay;

  /// Stamps the generated requests.
  final Clock clock;

  /// Makes up rider requests while a driver watches the open requests; none
  /// means the feed only shows rides created through [createRide].
  final SimulatedRequestFactory? requestFactory;

  /// How long after a driver starts watching the first request appears.
  final Duration firstRequestDelay;

  /// The gap between generated requests after the first.
  final Duration requestInterval;

  /// Generated requests still `requested` at once; a tick above it is skipped.
  final int maxOpenGenerated;

  /// Makes the id of each generated ride; a UUID v4 like every other ride.
  final String Function() newId;

  /// Adds a made-up past for a user the first time their history is read; none
  /// means the history only holds rides made through this store.
  final SimulatedHistorySeeder? historySeeder;

  final Map<String, Map<String, Object?>> _docs = {};
  final Set<String> _seededRiders = {};
  final Set<String> _seededDrivers = {};
  final Set<String> _generatedIds = {};

  /// Stands in for `riderRatings/{rideId}`, which riders can never read.
  final Map<String, Map<String, Object?>> _riderReviews = {};
  Timer? _generator;
  var _feedListeners = 0;

  /// The id of each ride as it changes.
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Future<void> createRide(RideModel ride) async {
    await Future<void>.delayed(latency);
    _docs[ride.id] = ride.toMap();
    _changes.add(ride.id);
    if (dispatch != null) {
      Timer(acceptDelay, () => unawaited(_autoAccept(ride)));
    }
  }

  Future<void> _autoAccept(RideModel ride) async {
    final matched = await dispatch?.pickDriver(ride);
    if (matched == null) return;
    try {
      final updated = _compareAndSet(
        ride.id,
        from: RideStatus.requested,
        to: RideStatus.accepted,
        driverId: matched.id,
      );
      tripDriver?.drive(
        ride: updated,
        driver: matched,
        advance: (from, to) => _compareAndSet(ride.id, from: from, to: to),
        readStatus: () => _statusOf(ride.id),
      );
    } on ServerException {
      // The rider cancelled or the request expired first.
    }
  }

  @override
  Future<RideModel?> getRide(String id) async {
    await Future<void>.delayed(latency);
    final doc = _docs[id];
    return doc == null ? null : RideModel.fromMap(id, doc);
  }

  @override
  Future<RideModel> updateStatus(
    String id, {
    required RideStatus from,
    required RideStatus to,
    CancelReason? cancelReason,
    String? driverId,
  }) async {
    await Future<void>.delayed(latency);
    return _compareAndSet(
      id,
      from: from,
      to: to,
      cancelReason: cancelReason,
      driverId: driverId,
    );
  }

  RideModel _compareAndSet(
    String id, {
    required RideStatus from,
    required RideStatus to,
    CancelReason? cancelReason,
    String? driverId,
  }) {
    final doc = _docs[id];
    if (doc == null) throw const ServerException('Ride not found');
    final current = RideModel.fromMap(id, doc);
    if (current.status != from) {
      throw const ServerException('Ride status changed');
    }
    if (!RideStateMachine.canTransition(from, to)) {
      throw const ServerException('Invalid status change');
    }
    final updated = current.withStatus(
      to,
      cancelReason: cancelReason,
      driverId: driverId,
      atMs: clock.now().millisecondsSinceEpoch,
    );
    _docs[id] = updated.toMap();
    _changes.add(id);
    if (to.isTerminal) tripDriver?.stop(id);
    return updated;
  }

  @override
  Future<RideModel> setDriverReview(
    String id, {
    required DriverReviewModel review,
    required int tip,
  }) async {
    await Future<void>.delayed(latency);
    final doc = _docs[id];
    if (doc == null) throw const ServerException('Ride not found');
    final current = RideModel.fromMap(id, doc);
    if (current.status != RideStatus.completed) {
      throw const ServerException('Ride not completed');
    }
    if (current.driverReview != null) throw const AlreadyRatedException();
    final updated = current.withReview(review, tip: tip);
    _docs[id] = updated.toMap();
    _changes.add(id);
    return updated;
  }

  @override
  Future<void> setRiderReview(
    String id, {
    required String driverId,
    required RiderReviewModel review,
  }) async {
    await Future<void>.delayed(latency);
    final doc = _docs[id];
    if (doc == null) throw const ServerException('Ride not found');
    final current = RideModel.fromMap(id, doc);
    if (current.status != RideStatus.completed) {
      throw const ServerException('Ride not completed');
    }
    if (current.driverId != driverId) {
      throw const ServerException('Not the ride driver');
    }
    if (_riderReviews.containsKey(id)) throw const AlreadyRatedException();
    _riderReviews[id] = review.toMap();
  }

  /// The stored rider review of ride [id], for tests; the app never reads it.
  @visibleForTesting
  Map<String, Object?>? riderReviewFor(String id) => _riderReviews[id];

  @override
  Future<List<RideModel>> fetchRiderHistory(
    String riderId, {
    int limit = 100,
  }) async {
    await Future<void>.delayed(latency);
    if (_seededRiders.add(riderId)) {
      _seed(historySeeder?.riderHistory(riderId));
    }
    return _history((ride) => ride.riderId == riderId, limit);
  }

  @override
  Future<List<RideModel>> fetchDriverHistory(
    String driverId, {
    int limit = 100,
  }) async {
    await Future<void>.delayed(latency);
    if (_seededDrivers.add(driverId)) {
      _seed(historySeeder?.driverHistory(driverId));
    }
    return _history((ride) => ride.driverId == driverId, limit);
  }

  void _seed(List<RideModel>? rides) {
    for (final ride in rides ?? const <RideModel>[]) {
      _docs[ride.id] = ride.toMap();
    }
  }

  List<RideModel> _history(bool Function(RideModel) owns, int limit) {
    final rides =
        [
            for (final MapEntry(:key, :value) in _docs.entries)
              RideModel.fromMap(key, value),
          ].where((ride) => ride.status.showsInHistory && owns(ride)).toList()
          ..sort((a, b) => b.requestedAtMs.compareTo(a.requestedAtMs));
    return rides.take(limit).toList();
  }

  RideStatus? _statusOf(String id) {
    final doc = _docs[id];
    return doc == null ? null : RideModel.statusOfMap(doc);
  }

  @override
  Stream<RideModel?> watchRide(String id) {
    late final StreamController<RideModel?> controller;
    StreamSubscription<String>? changes;

    void emitCurrent() {
      final doc = _docs[id];
      try {
        controller.add(doc == null ? null : RideModel.fromMap(id, doc));
      } on Object catch (e, st) {
        controller.addError(e, st);
      }
    }

    controller = StreamController<RideModel?>(
      onListen: () {
        // Listen for changes before reading, so none slips in between.
        changes = _changes.stream
            .where((changed) => changed == id)
            .listen((_) => emitCurrent());
        emitCurrent();
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Stream<List<RideModel>> watchOpenRequests({
    required Coordinates center,
    required RideType rideType,
    required double radiusMeters,
  }) {
    late final StreamController<List<RideModel>> controller;
    StreamSubscription<String>? changes;

    void emitCurrent() {
      try {
        final open = <RideModel>[];
        for (final MapEntry(:key, :value) in _docs.entries) {
          final ride = RideModel.fromMap(key, value);
          if (ride.status == RideStatus.requested &&
              ride.rideType == rideType &&
              GeoMath.distanceMeters(center, ride.pickup.coordinates) <=
                  radiusMeters) {
            open.add(ride);
          }
        }
        open.sort((a, b) => a.requestedAtMs.compareTo(b.requestedAtMs));
        controller.add(open);
      } on Object catch (e, st) {
        controller.addError(e, st);
      }
    }

    controller = StreamController<List<RideModel>>(
      onListen: () {
        changes = _changes.stream.listen((_) => emitCurrent());
        emitCurrent();
        _feedListeners++;
        _startGenerator(center, rideType);
      },
      onCancel: () {
        if (--_feedListeners == 0) _stopGenerator();
        return changes?.cancel();
      },
    );
    return controller.stream;
  }

  void _startGenerator(Coordinates center, RideType rideType) {
    if (requestFactory == null || _generator != null) return;
    _generator = Timer(firstRequestDelay, () {
      _generate(center, rideType);
      _generator = Timer.periodic(
        requestInterval,
        (_) => _generate(center, rideType),
      );
    });
  }

  void _stopGenerator() {
    _generator?.cancel();
    _generator = null;
  }

  void _generate(Coordinates center, RideType rideType) {
    final factory = requestFactory;
    if (factory == null) return;
    final open = _generatedIds.where(
      (id) => RideModel.fromMap(id, _docs[id]!).status == RideStatus.requested,
    );
    if (open.length >= maxOpenGenerated) return;
    final ride = factory.build(
      id: newId(),
      near: center,
      rideType: rideType,
      requestedAt: clock.now(),
    );
    _docs[ride.id] = ride.toMap();
    _generatedIds.add(ride.id);
    _changes.add(ride.id);
    // Not tied to the feed: an unanswered request still expires.
    Timer(RideTimeouts.driverSearch, () => _expire(ride.id));
  }

  void _expire(String id) {
    try {
      _compareAndSet(
        id,
        from: RideStatus.requested,
        to: RideStatus.noDriverFound,
      );
    } on ServerException {
      // A driver accepted it first.
    }
  }
}
