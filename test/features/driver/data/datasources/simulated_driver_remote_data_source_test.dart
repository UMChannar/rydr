import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/driver/data/datasources/simulated_driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';

import '../../driver_fixtures.dart';

DriverLocationModel _model({int at = 1, bool online = true}) =>
    DriverLocationModel.fromEntity(
      sampleDriverLocation,
      updatedAtMs: at,
      isOnline: online,
    );

void main() {
  test('going online writes an online document after the latency', () {
    fakeAsync((async) {
      final source = SimulatedDriverRemoteDataSource();
      source.setOnline(_model());
      async.elapse(const Duration(milliseconds: 299));
      expect(source.documentFor(sampleDriverId), isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(source.documentFor(sampleDriverId)?['isOnline'], isTrue);
    });
  });

  test('updating the location of an online driver rewrites the document', () {
    fakeAsync((async) {
      final source = SimulatedDriverRemoteDataSource();
      source.setOnline(_model());
      async.elapse(const Duration(seconds: 1));
      source.updateLocation(_model(at: 99));
      async.elapse(const Duration(seconds: 1));
      expect(source.documentFor(sampleDriverId)?['updatedAt'], 99);
    });
  });

  test('going offline keeps the document marked offline', () {
    fakeAsync((async) {
      final source = SimulatedDriverRemoteDataSource();
      source.setOnline(_model());
      async.elapse(const Duration(seconds: 1));
      source.setOffline(sampleDriverId);
      async.elapse(const Duration(seconds: 1));
      expect(source.documentFor(sampleDriverId)?['isOnline'], isFalse);
    });
  });

  test('updating the location while offline throws', () {
    fakeAsync((async) {
      final source = SimulatedDriverRemoteDataSource();
      Object? error;
      source.updateLocation(_model()).catchError((Object e) => error = e);
      async.elapse(const Duration(seconds: 1));
      expect(error, isA<ServerException>());

      source.setOnline(_model());
      source.setOffline(sampleDriverId);
      async.elapse(const Duration(seconds: 1));
      error = null;
      source.updateLocation(_model()).catchError((Object e) => error = e);
      async.elapse(const Duration(seconds: 1));
      expect(error, isA<ServerException>());
    });
  });
}
