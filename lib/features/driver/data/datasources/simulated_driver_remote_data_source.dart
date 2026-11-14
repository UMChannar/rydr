import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';

/// Stands in for the `drivers` collection until the Firebase swap. Documents
/// live in memory as maps, like Firestore data would.
class SimulatedDriverRemoteDataSource implements DriverRemoteDataSource {
  SimulatedDriverRemoteDataSource({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  final Map<String, Map<String, Object?>> _docs = {};

  /// The id of each driver document as it changes.
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Future<void> setOnline(DriverLocationModel model) async {
    await Future<void>.delayed(latency);
    _docs[model.driverId] = model.toMap();
    _changes.add(model.driverId);
  }

  @override
  Future<void> updateLocation(DriverLocationModel model) async {
    await Future<void>.delayed(latency);
    if (_docs[model.driverId]?['isOnline'] != true) {
      throw const ServerException('Driver is offline');
    }
    _docs[model.driverId] = model.toMap();
    _changes.add(model.driverId);
  }

  @override
  Future<void> setOffline(String driverId) async {
    await Future<void>.delayed(latency);
    final doc = _docs[driverId];
    if (doc == null) return;
    _docs[driverId] = {...doc, 'isOnline': false};
    _changes.add(driverId);
  }

  @override
  Stream<DriverLocationModel?> watchDriver(String driverId) {
    late final StreamController<DriverLocationModel?> controller;
    StreamSubscription<String>? changes;

    void emitCurrent() {
      final doc = _docs[driverId];
      try {
        controller.add(
          doc == null ? null : DriverLocationModel.fromMap(driverId, doc),
        );
      } on Object catch (e, st) {
        controller.addError(e, st);
      }
    }

    controller = StreamController<DriverLocationModel?>(
      onListen: () {
        // Listen for changes before reading, so none slips in between.
        changes = _changes.stream
            .where((changed) => changed == driverId)
            .listen((_) => emitCurrent());
        emitCurrent();
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @visibleForTesting
  Map<String, Object?>? documentFor(String id) => _docs[id];
}
