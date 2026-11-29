import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';

/// Stands in for the `drivers` collection until the Firebase swap. Documents
/// live in memory as maps, like Firestore data would. Going online opens an
/// online session and going offline closes it, as the `drivers/{id}/sessions`
/// subcollection will be written in the same batch.
class SimulatedDriverRemoteDataSource implements DriverRemoteDataSource {
  SimulatedDriverRemoteDataSource({
    this.latency = const Duration(milliseconds: 300),
    this.clock = const SystemClock(),
    this.sessionSeeder,
  });

  final Duration latency;
  final Clock clock;

  /// Past sessions to start a driver off with, given once per driver. Null
  /// starts everyone with none.
  final List<OnlineSessionModel> Function(String driverId)? sessionSeeder;

  final Map<String, Map<String, Object?>> _docs = {};
  final Map<String, List<OnlineSessionModel>> _sessions = {};

  /// The id of each driver whose sessions changed.
  final StreamController<String> _sessionChanges = StreamController.broadcast();

  /// The id of each driver document as it changes.
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Future<void> setOnline(DriverLocationModel model) async {
    await Future<void>.delayed(latency);
    _docs[model.driverId] = model.toMap();
    _changes.add(model.driverId);
    final sessions = _sessionsOf(model.driverId);
    if (!sessions.any((s) => s.isOpen)) {
      sessions.add(
        OnlineSessionModel(startedAtMs: clock.now().millisecondsSinceEpoch),
      );
      _sessionChanges.add(model.driverId);
    }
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
    final sessions = _sessionsOf(driverId);
    final open = sessions.indexWhere((s) => s.isOpen);
    if (open >= 0) {
      sessions[open] = sessions[open].closedAt(
        clock.now().millisecondsSinceEpoch,
      );
      _sessionChanges.add(driverId);
    }
  }

  /// The driver's sessions, seeded the first time they are needed.
  List<OnlineSessionModel> _sessionsOf(String driverId) =>
      _sessions.putIfAbsent(
        driverId,
        () => [...?sessionSeeder?.call(driverId)],
      );

  @override
  Stream<List<OnlineSessionModel>> watchOnlineSessions(
    String driverId, {
    required DateTime since,
  }) {
    final sinceMs = since.toUtc().millisecondsSinceEpoch;
    late final StreamController<List<OnlineSessionModel>> controller;
    StreamSubscription<String>? changes;

    void emitCurrent() => controller.add([
      for (final s in _sessionsOf(driverId))
        if (s.isOpen || s.endedAtMs! >= sinceMs) s,
    ]);

    controller = StreamController<List<OnlineSessionModel>>(
      onListen: () {
        changes = _sessionChanges.stream
            .where((changed) => changed == driverId)
            .listen((_) => emitCurrent());
        emitCurrent();
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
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
