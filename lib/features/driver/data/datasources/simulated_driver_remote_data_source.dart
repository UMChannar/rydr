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

  @override
  Future<void> setOnline(DriverLocationModel model) async {
    await Future<void>.delayed(latency);
    _docs[model.driverId] = model.toMap();
  }

  @override
  Future<void> updateLocation(DriverLocationModel model) async {
    await Future<void>.delayed(latency);
    if (_docs[model.driverId]?['isOnline'] != true) {
      throw const ServerException('Driver is offline');
    }
    _docs[model.driverId] = model.toMap();
  }

  @override
  Future<void> setOffline(String driverId) async {
    await Future<void>.delayed(latency);
    final doc = _docs[driverId];
    if (doc != null) _docs[driverId] = {...doc, 'isOnline': false};
  }

  @visibleForTesting
  Map<String, Object?>? documentFor(String id) => _docs[id];
}
