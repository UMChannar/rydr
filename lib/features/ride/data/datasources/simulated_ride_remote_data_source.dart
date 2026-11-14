import 'dart:async';

import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';

/// Stands in for the `rides` collection until the Firebase swap. Rides live in
/// memory as document maps, so every read goes through [RideModel.fromMap]
/// the way a Firestore snapshot would. Registered as a singleton: the screen
/// that creates a ride and the one that watches it share the same store.
class SimulatedRideRemoteDataSource implements RideRemoteDataSource {
  SimulatedRideRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.dispatch,
    this.acceptDelay = const Duration(seconds: 5),
  });

  final Duration latency;

  /// Picks the simulated driver who accepts each new ride; none means rides
  /// stay `requested`.
  final SimulatedDriverDispatch? dispatch;

  /// How long after creation the simulated driver accepts.
  final Duration acceptDelay;

  final Map<String, Map<String, Object?>> _docs = {};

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
    final driverId = await dispatch?.pickDriver(ride);
    if (driverId == null) return;
    try {
      _compareAndSet(
        ride.id,
        from: RideStatus.requested,
        to: RideStatus.accepted,
        driverId: driverId,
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
    final updated = current.withStatus(
      to,
      cancelReason: cancelReason,
      driverId: driverId,
    );
    _docs[id] = updated.toMap();
    _changes.add(id);
    return updated;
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
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }
}
