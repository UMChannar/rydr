import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/datasources/already_rated_exception.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver_params.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider_params.dart';
import 'package:rydr/features/ride/data/repositories/ride_repository_impl.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

import '../../../booking/booking_fixtures.dart';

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
    registerFallbackValue(const DriverReviewModel(stars: 1, ratedAtMs: 0));
    registerFallbackValue(const RiderReviewModel(stars: 1, ratedAtMs: 0));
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
      expect(
        (result as Err<Ride>).failure,
        const ValidationFailure('Only an accepted ride takes a driver.'),
      );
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

    group('cancel racing another writer', () {
      void stubReads(RideModel first, RideModel second) {
        var reads = 0;
        when(() => remote.getRide(sampleRideId)).thenAnswer(
          (_) async => ++reads == 1 ? first : second,
        );
      }

      void stubUpdate(RideStatus from, {Object? throws, RideModel? returns}) {
        final call = when(
          () => remote.updateStatus(
            sampleRideId,
            from: from,
            to: RideStatus.cancelledByRider,
          ),
        );
        if (throws != null) {
          call.thenThrow(throws);
        } else {
          call.thenAnswer((_) async => returns!);
        }
      }

      void verifyUpdates(List<RideStatus> froms) {
        for (final from in froms) {
          verify(
            () => remote.updateStatus(
              sampleRideId,
              from: from,
              to: RideStatus.cancelledByRider,
            ),
          ).called(1);
        }
      }

      const moved = ValidationFailure('This ride can no longer be changed.');

      test('retries once from accepted when the fee is the same', () async {
        final accepted = model.withStatus(
          RideStatus.accepted,
          driverId: 'driver-1',
        );
        final cancelled = accepted.withStatus(RideStatus.cancelledByRider);
        stubReads(model, accepted);
        stubUpdate(RideStatus.requested, throws: const ServerException());
        stubUpdate(RideStatus.accepted, returns: cancelled);

        final result = await repository.changeStatus(
          sampleRideId,
          RideStatus.cancelledByRider,
        );

        expect((result as Ok<Ride>).value, cancelled.toEntity());
        verifyUpdates([RideStatus.requested, RideStatus.accepted]);
      });

      test('does not retry when the fee would change', () async {
        final arriving = model.withStatus(RideStatus.driverArriving);
        stubReads(arriving, model.withStatus(RideStatus.driverArrived));
        stubUpdate(RideStatus.driverArriving, throws: const ServerException());

        final result = await repository.changeStatus(
          sampleRideId,
          RideStatus.cancelledByRider,
        );

        expect((result as Err<Ride>).failure, moved);
        verifyUpdates([RideStatus.driverArriving]);
        verifyNever(
          () => remote.updateStatus(
            sampleRideId,
            from: RideStatus.driverArrived,
            to: RideStatus.cancelledByRider,
          ),
        );
      });

      test('does not retry when the transition is no longer allowed', () async {
        stubReads(model, model.withStatus(RideStatus.noDriverFound));
        stubUpdate(RideStatus.requested, throws: const ServerException());

        final result = await repository.changeStatus(
          sampleRideId,
          RideStatus.cancelledByRider,
        );

        expect((result as Err<Ride>).failure, moved);
        verifyUpdates([RideStatus.requested]);
      });

      test('a failed retry is not retried again', () async {
        final accepted = model.withStatus(
          RideStatus.accepted,
          driverId: 'driver-1',
        );
        var reads = 0;
        when(() => remote.getRide(sampleRideId)).thenAnswer(
          (_) async => ++reads == 1 ? model : accepted,
        );
        stubUpdate(RideStatus.requested, throws: const ServerException());
        stubUpdate(RideStatus.accepted, throws: const NetworkException());

        final result = await repository.changeStatus(
          sampleRideId,
          RideStatus.cancelledByRider,
        );

        expect((result as Err<Ride>).failure, const NetworkFailure());
        verifyUpdates([RideStatus.requested, RideStatus.accepted]);
        verify(() => remote.getRide(sampleRideId)).called(3);
      });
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
            return reads == 1
                ? model
                : model.withStatus(RideStatus.driverArrived);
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

  group('watchOpenRequests', () {
    const query = OpenRideRequestsQuery(
      center: blueArea,
      rideType: RideType.economy,
      radiusMeters: 3000,
    );

    void stubFeed(Stream<List<RideModel>> feed) => when(
      () => remote.watchOpenRequests(
        center: blueArea,
        rideType: RideType.economy,
        radiusMeters: 3000,
      ),
    ).thenAnswer((_) => feed);

    test('maps the documents to entities', () async {
      stubFeed(
        Stream.fromIterable([
          <RideModel>[],
          [model],
        ]),
      );

      final results = await repository.watchOpenRequests(query).toList();

      expect((results[0] as Ok<List<Ride>>).value, isEmpty);
      expect((results[1] as Ok<List<Ride>>).value, [sampleRide]);
    });

    test('a stream error becomes a failure', () async {
      stubFeed(Stream.error(const NetworkException()));

      final result = await repository.watchOpenRequests(query).first;

      expect((result as Err<List<Ride>>).failure, const NetworkFailure());
    });
  });

  group('rateDriver', () {
    final completed = RideModel.fromEntity(completedSampleRide());
    final now = DateTime.utc(2026, 11, 8, 14);
    const params = RateDriverParams(
      rideId: sampleRideId,
      riderId: sampleRiderId,
      stars: 5,
      tags: {DriverTag.polite},
      comment: '  Thanks  ',
      tip: 10000,
    );

    void verifyNoWrite() => verifyNever(
      () => remote.setDriverReview(
        any(),
        review: any(named: 'review'),
        tip: any(named: 'tip'),
      ),
    );

    test('stores the trimmed review stamped with the clock', () async {
      final expectedReview = DriverReviewModel.fromEntity(
        DriverReview(
          stars: 5,
          tags: const {DriverTag.polite},
          comment: 'Thanks',
          ratedAt: now,
        ),
      );
      final updated = RideModel.fromEntity(
        completedSampleRide(
          driverReview: expectedReview.toEntity(),
          tip: 10000,
        ),
      );
      when(() => remote.getRide(sampleRideId))
          .thenAnswer((_) async => completed);
      when(
        () => remote.setDriverReview(
          sampleRideId,
          review: expectedReview,
          tip: 10000,
        ),
      ).thenAnswer((_) async => updated);

      final result = await repository.rateDriver(params);

      expect((result as Ok<Ride>).value, updated.toEntity());
      expect(result.value.tip, 10000);
    });

    test('an unknown ride is a ValidationFailure', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => null);

      final result = await repository.rateDriver(params);

      expect((result as Err<Ride>).failure, isA<ValidationFailure>());
      verifyNoWrite();
    });

    test('an already rated ride is rejected without a write', () async {
      final rated = RideModel.fromEntity(
        completedSampleRide(
          driverReview: DriverReview(stars: 3, ratedAt: now),
        ),
      );
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => rated);

      final result = await repository.rateDriver(params);

      expect((result as Err<Ride>).failure, isA<ValidationFailure>());
      verifyNoWrite();
    });

    final invalid = <String, (RateDriverParams, RideModel)>{
      'ride not completed': (
        params,
        RideModel.fromEntity(
          completedSampleRide(status: RideStatus.inProgress),
        ),
      ),
      'stars out of range': (
        const RateDriverParams(
          rideId: sampleRideId,
          riderId: sampleRiderId,
          stars: 6,
        ),
        completed,
      ),
      'comment too long': (
        RateDriverParams(
          rideId: sampleRideId,
          riderId: sampleRiderId,
          stars: 5,
          comment: 'a' * 201,
        ),
        completed,
      ),
      'tip not a preset': (
        const RateDriverParams(
          rideId: sampleRideId,
          riderId: sampleRiderId,
          stars: 5,
          tip: 1234,
        ),
        completed,
      ),
      'not the ride owner': (
        const RateDriverParams(
          rideId: sampleRideId,
          riderId: 'uid-2',
          stars: 5,
        ),
        completed,
      ),
    };
    for (final MapEntry(:key, value: (input, ride)) in invalid.entries) {
      test('$key is rejected without a write', () async {
        when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => ride);

        final result = await repository.rateDriver(input);

        expect((result as Err<Ride>).failure, isA<ValidationFailure>());
        verifyNoWrite();
      });
    }

    test(
      'an AlreadyRatedException becomes the already rated failure',
      () async {
        when(() => remote.getRide(sampleRideId))
            .thenAnswer((_) async => completed);
        when(
          () => remote.setDriverReview(
            any(),
            review: any(named: 'review'),
            tip: any(named: 'tip'),
          ),
        ).thenThrow(const AlreadyRatedException());

        final result = await repository.rateDriver(params);

        expect(
          (result as Err<Ride>).failure,
          const ValidationFailure('This ride has already been rated.'),
        );
      },
    );

    test('a ServerException on write becomes a ServerFailure', () async {
      when(() => remote.getRide(sampleRideId))
          .thenAnswer((_) async => completed);
      when(
        () => remote.setDriverReview(
          any(),
          review: any(named: 'review'),
          tip: any(named: 'tip'),
        ),
      ).thenThrow(const ServerException('Already rated'));

      final result = await repository.rateDriver(params);

      expect((result as Err<Ride>).failure, const ServerFailure());
    });
  });

  group('rateRider', () {
    final completed = RideModel.fromEntity(completedSampleRide());
    const params = RateRiderParams(
      rideId: sampleRideId,
      driverId: 'driver-1',
      stars: 4,
      tags: {RiderTag.onTime},
    );

    void verifyNoWrite() => verifyNever(
      () => remote.setRiderReview(
        any(),
        driverId: any(named: 'driverId'),
        review: any(named: 'review'),
      ),
    );

    test('stores the review stamped with the clock', () async {
      final expectedReview = RiderReviewModel(
        stars: 4,
        tags: const {RiderTag.onTime},
        ratedAtMs: DateTime.utc(2026, 11, 8, 14).millisecondsSinceEpoch,
      );
      when(() => remote.getRide(sampleRideId))
          .thenAnswer((_) async => completed);
      when(
        () => remote.setRiderReview(
          sampleRideId,
          driverId: 'driver-1',
          review: expectedReview,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.rateRider(params);

      expect(result, isA<Ok<void>>());
      verify(
        () => remote.setRiderReview(
          sampleRideId,
          driverId: 'driver-1',
          review: expectedReview,
        ),
      ).called(1);
    });

    test('an unknown ride is a ValidationFailure', () async {
      when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => null);

      final result = await repository.rateRider(params);

      expect((result as Err<void>).failure, isA<ValidationFailure>());
      verifyNoWrite();
    });

    final invalid = <String, (RateRiderParams, RideModel)>{
      'wrong driver': (
        const RateRiderParams(
          rideId: sampleRideId,
          driverId: 'driver-2',
          stars: 4,
        ),
        completed,
      ),
      'ride not completed': (
        params,
        RideModel.fromEntity(
          completedSampleRide(status: RideStatus.inProgress),
        ),
      ),
      'stars out of range': (
        const RateRiderParams(
          rideId: sampleRideId,
          driverId: 'driver-1',
          stars: 0,
        ),
        completed,
      ),
    };
    for (final MapEntry(:key, value: (input, ride)) in invalid.entries) {
      test('$key is rejected without a write', () async {
        when(() => remote.getRide(sampleRideId)).thenAnswer((_) async => ride);

        final result = await repository.rateRider(input);

        expect((result as Err<void>).failure, isA<ValidationFailure>());
        verifyNoWrite();
      });
    }

    test(
      'an AlreadyRatedException becomes the already rated failure',
      () async {
        when(() => remote.getRide(sampleRideId))
            .thenAnswer((_) async => completed);
        when(
          () => remote.setRiderReview(
            any(),
            driverId: any(named: 'driverId'),
            review: any(named: 'review'),
          ),
        ).thenThrow(const AlreadyRatedException());

        final result = await repository.rateRider(params);

        expect(
          (result as Err<void>).failure,
          const ValidationFailure('This ride has already been rated.'),
        );
      },
    );

    test('a ServerException on write becomes a ServerFailure', () async {
      when(() => remote.getRide(sampleRideId))
          .thenAnswer((_) async => completed);
      when(
        () => remote.setRiderReview(
          any(),
          driverId: any(named: 'driverId'),
          review: any(named: 'review'),
        ),
      ).thenThrow(const ServerException('Already rated'));

      final result = await repository.rateRider(params);

      expect((result as Err<void>).failure, const ServerFailure());
    });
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
