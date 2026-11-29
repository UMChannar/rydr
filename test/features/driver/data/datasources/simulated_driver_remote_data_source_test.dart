import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/driver/data/datasources/simulated_driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

import '../../../../helpers/fake_clock.dart';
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

  group('watchDriver', () {
    test('emits null for an unknown driver, then each change', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource();
        final seen = <DriverLocationModel?>[];
        final sub = source.watchDriver(sampleDriverId).listen(seen.add);
        async.flushMicrotasks();
        expect(seen, [isNull]);

        source.setOnline(_model());
        async.elapse(const Duration(seconds: 1));
        expect(seen.length, 2);
        expect(seen.last?.isOnline, isTrue);

        source.updateLocation(_model(at: 99));
        async.elapse(const Duration(seconds: 1));
        expect(seen.last?.updatedAtMs, 99);

        source.setOffline(sampleDriverId);
        async.elapse(const Duration(seconds: 1));
        expect(seen.last?.isOnline, isFalse);
        unawaited(sub.cancel());
      });
    });

    test('emits the current document first and ignores other drivers', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource();
        source.setOnline(_model());
        async.elapse(const Duration(seconds: 1));
        final seen = <DriverLocationModel?>[];
        final sub = source.watchDriver(sampleDriverId).listen(seen.add);
        async.flushMicrotasks();
        expect(seen.single?.driverId, sampleDriverId);

        source.setOnline(
          DriverLocationModel.fromEntity(
            const DriverLocation(
              driverId: 'other',
              rideType: RideType.bike,
              position: Coordinates(33, 73),
              bearing: 0,
            ),
            updatedAtMs: 1,
            isOnline: true,
          ),
        );
        async.elapse(const Duration(seconds: 1));
        expect(seen, hasLength(1));
        unawaited(sub.cancel());
      });
    });

    test('reports a malformed document as a ServerException', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource();
        source.setOnline(_model());
        async.elapse(const Duration(seconds: 1));
        source.documentFor(sampleDriverId)!['lat'] = 'bad';
        Object? error;
        final sub = source
            .watchDriver(sampleDriverId)
            .listen((_) {}, onError: (Object e) => error = e);
        async.flushMicrotasks();
        expect(error, isA<ServerException>());
        unawaited(sub.cancel());
      });
    });
  });

  group('online sessions', () {
    final start = DateTime.utc(2026, 11, 28, 9);

    test('going online opens a session and going offline closes it', () {
      fakeAsync((async) {
        final clock = FakeClock(start);
        final source = SimulatedDriverRemoteDataSource(clock: clock);
        final seen = <List<OnlineSessionModel>>[];
        final sub = source
            .watchOnlineSessions(
              sampleDriverId,
              since: start.subtract(const Duration(days: 1)),
            )
            .listen(seen.add);
        async.flushMicrotasks();
        expect(seen.single, isEmpty);

        source.setOnline(_model());
        async.elapse(const Duration(seconds: 1));
        expect(seen.last.single.isOpen, isTrue);
        expect(
          seen.last.single.startedAtMs,
          start.millisecondsSinceEpoch,
        );

        clock.advance(const Duration(hours: 2));
        source.setOffline(sampleDriverId);
        async.elapse(const Duration(seconds: 1));
        expect(seen.last.single.isOpen, isFalse);
        expect(
          seen.last.single.endedAtMs,
          start.add(const Duration(hours: 2)).millisecondsSinceEpoch,
        );
        unawaited(sub.cancel());
      });
    });

    test('going online twice does not open a second session', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource(clock: FakeClock(start));
        List<OnlineSessionModel>? latest;
        final sub = source
            .watchOnlineSessions(sampleDriverId, since: DateTime.utc(2026))
            .listen((sessions) => latest = sessions);
        source.setOnline(_model());
        async.elapse(const Duration(seconds: 1));
        source.setOnline(_model(at: 2));
        async.elapse(const Duration(seconds: 1));
        expect(latest, hasLength(1));

        source.setOffline(sampleDriverId);
        async.elapse(const Duration(seconds: 1));
        source.setOnline(_model(at: 3));
        async.elapse(const Duration(seconds: 1));
        expect(latest, hasLength(2));
        unawaited(sub.cancel());
      });
    });

    test('going offline without being online records nothing', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource(clock: FakeClock(start));
        List<OnlineSessionModel>? latest;
        final sub = source
            .watchOnlineSessions(sampleDriverId, since: DateTime.utc(2026))
            .listen((sessions) => latest = sessions);
        source.setOffline(sampleDriverId);
        async.elapse(const Duration(seconds: 1));
        expect(latest, isEmpty);
        unawaited(sub.cancel());
      });
    });

    test('since keeps open sessions and those ending on or after it', () {
      fakeAsync((async) {
        final source = SimulatedDriverRemoteDataSource(
          clock: FakeClock(start),
          sessionSeeder: (_) => [
            const OnlineSessionModel(startedAtMs: 100, endedAtMs: 199),
            const OnlineSessionModel(startedAtMs: 100, endedAtMs: 200),
            const OnlineSessionModel(startedAtMs: 300, endedAtMs: 400),
            const OnlineSessionModel(startedAtMs: 500),
          ],
        );
        List<OnlineSessionModel>? latest;
        final sub = source
            .watchOnlineSessions(
              sampleDriverId,
              since: DateTime.fromMillisecondsSinceEpoch(200, isUtc: true),
            )
            .listen((sessions) => latest = sessions);
        async.flushMicrotasks();
        expect(latest!.map((s) => s.endedAtMs), [200, 400, null]);
        unawaited(sub.cancel());
      });
    });

    test('seeds each driver once, and only when given a seeder', () {
      fakeAsync((async) {
        var calls = 0;
        final source = SimulatedDriverRemoteDataSource(
          clock: FakeClock(start),
          sessionSeeder: (id) {
            calls++;
            return [const OnlineSessionModel(startedAtMs: 1, endedAtMs: 2)];
          },
        );
        final since = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
        final latest = <List<OnlineSessionModel>>[];
        final subs = [
          for (var i = 0; i < 2; i++)
            source
                .watchOnlineSessions(sampleDriverId, since: since)
                .listen(latest.add),
        ];
        async.elapse(const Duration(seconds: 1));
        expect(calls, 1);
        expect(latest.map((l) => l.length), [1, 1]);

        final bare = SimulatedDriverRemoteDataSource(clock: FakeClock(start));
        List<OnlineSessionModel>? none;
        subs.add(
          bare
              .watchOnlineSessions(sampleDriverId, since: since)
              .listen((l) => none = l),
        );
        async.elapse(const Duration(seconds: 1));
        expect(none, isEmpty);
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
      });
    });
  });
}
