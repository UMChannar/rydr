import 'dart:async';

import 'package:rydr/core/error/exceptions.dart';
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
  });

  final Duration latency;

  final Map<String, Map<String, Object?>> _docs = {};

  /// The id of each ride as it changes.
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Future<void> createRide(RideModel ride) async {
    await Future<void>.delayed(latency);
    _docs[ride.id] = ride.toMap();
    _changes.add(ride.id);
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
  }) async {
    await Future<void>.delayed(latency);
    final doc = _docs[id];
    if (doc == null) throw const ServerException('Ride not found');
    final current = RideModel.fromMap(id, doc);
    if (current.status != from) {
      throw const ServerException('Ride status changed');
    }
    final updated = current.withStatus(to, cancelReason: cancelReason);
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
}
