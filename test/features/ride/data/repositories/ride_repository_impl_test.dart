import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/repositories/ride_repository_impl.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fake_clock.dart';
import '../../ride_fixtures.dart';

class _MockRemote extends Mock implements RideRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

class _FixedUuid extends Mock implements Uuid {}

void main() {
  late _MockRemote remote;
  late _MockLogger logger;
  late RideRepositoryImpl repository;
  final model = RideModel.fromEntity(sampleRide);

  setUpAll(() {
    registerFallbackValue(model);
    registerFallbackValue(RideStatus.requested);
  });

  setUp(() {
    remote = _MockRemote();
    logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    final uuid = _FixedUuid();
    when(uuid.v4).thenReturn(sampleRideId);
    repository = RideRepositoryImpl(
      remote: remote,
      uuid: uuid,
      clock: FakeClock(DateTime.utc(2026, 11, 8, 14)),
      logger: logger,
    );
  });

  group('changeStatus', () {
    void verifyNoUpdate() => verifyNever(
      () => remote.updateStatus(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
        cancelReason: any(named: 'cancelReason'),
        driverId: any(named: 'driverId'),
      ),
    );

    test('valid cancellation forwards current status and reason', () async {
      final updated = model.withStatus(
        RideStatus.cancelledByRider,
        cancelReason: CancelReason.other,
      );
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      when(
        () => remote.updateStatus(
          sampleRideId,
          from: RideStatus.requested,
          to: RideStatus.cancelledByRider,
          cancelReason: CancelReason.other,
        ),
      ).thenAnswer((_) async => updated);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.cancelledByRider,
        reason: CancelReason.other,
      );
      expect((result as Ok<Ride>).value, updated.toEntity());
      verify(
        () => remote.updateStatus(
          sampleRideId,
          from: RideStatus.requested,
          to: RideStatus.cancelledByRider,
          cancelReason: CancelReason.other,
        ),
      ).called(1);
    });
    test('invalid move fails without writing', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.completed,
      );
      expect(
        (result as Err<Ride>).failure,
        const ValidationFailure('This ride can no longer be changed.'),
      );
      verifyNoUpdate();
    });
    test('reason for a non cancellation fails without writing', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.accepted,
        reason: CancelReason.other,
        driverId: 'driver-1',
      );
      expect((result as Err<Ride>).failure, isA<ValidationFailure>());
      verifyNoUpdate();
    });
    test('accepting without a driver fails without writing', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.accepted,
      );
      expect(
        (result as Err<Ride>).failure,
        const ValidationFailure('An accepted ride needs a driver.'),
      );
      verifyNoUpdate();
    });
    test('a driver on a non accepted status fails without writing', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.cancelledByRider,
        driverId: 'driver-1',
      );
      expect((result as Err<Ride>).failure, isA<ValidationFailure>());
      verifyNoUpdate();
    });
    test('accepting forwards the driver to the remote', () async {
      final updated = model.withStatus(
        RideStatus.accepted,
        driverId: 'driver-1',
      );
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => model);
      when(
        () => remote.updateStatus(
          sampleRideId,
          from: RideStatus.requested,
          to: RideStatus.accepted,
          driverId: 'driver-1',
        ),
      ).thenAnswer((_) async => updated);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.accepted,
        driverId: 'driver-1',
      );
      expect((result as Ok<Ride>).value.driverId, 'driver-1');
    });
    test('missing ride becomes ServerFailure', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => null);
      final result = await repository.changeStatus(
        sampleRideId,
        RideStatus.accepted,
      );
      expect((result as Err<Ride>).failure, const ServerFailure());
      verifyNoUpdate();
    });
    for (final MapEntry(key: error, value: failure) in <Object, Failure>{
      const NetworkException(): const NetworkFailure(),
      const ServerException(): const ServerFailure(),
      StateError('boom'): const UnexpectedFailure(),
    }.entries) {
      test('read ${error.runtimeType} becomes $failure', () async {
        when(() => remote.getRide(sampleRideId)).thenThrow(error);
        final result = await repository.changeStatus(
          sampleRideId,
          RideStatus.accepted,
        );
        expect((result as Err<Ride>).failure, failure);
        verifyNoUpdate();
      });
      test(
        'update ${error.runtimeType} with unchanged status becomes $failure',
        () async {
          when(() => remote.getRide(sampleRideId))
              .thenAnswer((_) async => model);
          when(
            () => remote.updateStatus(
              sampleRideId,
              from: RideStatus.requested,
              to: RideStatus.accepted,
              driverId: 'driver-1',
            ),
          ).thenThrow(error);
          final result = await repository.changeStatus(
            sampleRideId,
            RideStatus.accepted,
            driverId: 'driver-1',
          );
          expect((result as Err<Ride>).failure, failure);
          verify(() => remote.getRide(sampleRideId)).called(2);
          verify(
            () => logger.error(
              'Data call failed: ${error.runtimeType}',
              error: error is AppException ? error : null,
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        },
      );
      test(
        'update ${error.runtimeType} with moved status becomes validation failure',
        () async {
          var reads = 0;
          when(() => remote.getRide(sampleRideId)).thenAnswer((_) async {
            reads++;
            return reads == 1 ? model : model.withStatus(RideStatus.accepted);
          });
          when(
            () => remote.updateStatus(
              sampleRideId,
              from: RideStatus.requested,
              to: RideStatus.cancelledByRider,
            ),
          ).thenThrow(error);

          final result = await repository.changeStatus(
            sampleRideId,
            RideStatus.cancelledByRider,
          );

          expect(
            (result as Err<Ride>).failure,
            const ValidationFailure('This ride can no longer be changed.'),
          );
          verify(() => remote.getRide(sampleRideId)).called(2);
        },
      );
      test(
        'update ${error.runtimeType} with failed reread preserves $failure',
        () async {
          var reads = 0;
          when(() => remote.getRide(sampleRideId)).thenAnswer((_) async {
            if (++reads == 1) return model;
            throw const CacheException();
          });
          when(
            () => remote.updateStatus(
              sampleRideId,
              from: RideStatus.requested,
              to: RideStatus.accepted,
              driverId: 'driver-1',
            ),
          ).thenThrow(error);

          final result = await repository.changeStatus(
            sampleRideId,
            RideStatus.accepted,
            driverId: 'driver-1',
          );

          expect((result as Err<Ride>).failure, failure);
          verify(() => remote.getRide(sampleRideId)).called(2);
          verify(
            () => logger.error(
              'Data call failed: ${error.runtimeType}',
              error: error is AppException ? error : null,
              stackTrace: any(named: 'stackTrace'),
            ),
          ).called(1);
        },
      );
    }
  });

  test('a request is saved as a requested ride with a new id', () async {
    when(() => remote.createRide(any())).thenAnswer((_) async {});

    final result = await repository.requestRide(sampleRequest);

    expect((result as Ok<Ride>).value, sampleRide);
    verify(() => remote.createRide(model)).called(1);
  });

  test('watching maps the document, and null stays null', () async {
    when(
      () => remote.watchRide(sampleRideId),
    ).thenAnswer((_) => Stream.fromIterable([null, model]));

    final results = await repository.watchRide(sampleRideId).toList();

    expect((results[0] as Ok<Ride?>).value, isNull);
    expect((results[1] as Ok<Ride?>).value, sampleRide);
  });

  final cases = <Object, Failure>{
    const NetworkException(): const NetworkFailure(),
    const ServerException(): const ServerFailure(),
    StateError('boom'): const UnexpectedFailure(),
  };
  for (final MapEntry(key: error, value: failure) in cases.entries) {
    test('${error.runtimeType} on request becomes $failure', () async {
      when(() => remote.createRide(any())).thenThrow(error);

      final result = await repository.requestRide(sampleRequest);

      expect((result as Err<Ride>).failure, failure);
    });

    test('${error.runtimeType} while watching becomes $failure', () async {
      when(
        () => remote.watchRide(any()),
      ).thenAnswer((_) => Stream.error(error));

      final result = await repository.watchRide(sampleRideId).first;

      expect((result as Err<Ride?>).failure, failure);
    });
  }
}
