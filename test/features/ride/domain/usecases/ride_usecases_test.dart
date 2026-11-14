import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride_params.dart';
import 'package:rydr/features/ride/domain/usecases/cancel_ride.dart';
import 'package:rydr/features/ride/domain/usecases/expire_ride_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_open_ride_requests.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

import '../../../booking/booking_fixtures.dart';

import '../../ride_fixtures.dart';

class _MockRepository extends Mock implements RideRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  group('status use cases', () {
    for (final failure in [false, true]) {
      test(
        'CancelRide forwards reason and result (failure: $failure)',
        () async {
          final Result<Ride> expected = failure
              ? const Err(NetworkFailure())
              : Ok(sampleRide);
          when(
            () => repository.changeStatus(
              sampleRideId,
              RideStatus.cancelledByRider,
              reason: CancelReason.plansChanged,
            ),
          ).thenAnswer((_) async => expected);
          final result = await CancelRide(repository)(
            const CancelRideParams(
              rideId: sampleRideId,
              reason: CancelReason.plansChanged,
            ),
          );
          expect(result, same(expected));
          verify(
            () => repository.changeStatus(
              sampleRideId,
              RideStatus.cancelledByRider,
              reason: CancelReason.plansChanged,
            ),
          ).called(1);
        },
      );
      test(
        'ExpireRideRequest forwards status and result (failure: $failure)',
        () async {
          final Result<Ride> expected = failure
              ? const Err(NetworkFailure())
              : Ok(sampleRide);
          when(
            () =>
                repository.changeStatus(sampleRideId, RideStatus.noDriverFound),
          ).thenAnswer((_) async => expected);
          expect(
            await ExpireRideRequest(repository)(sampleRideId),
            same(expected),
          );
        },
      );
    }
    test('cancellation parameters have value equality without leaking ids', () {
      const params = CancelRideParams(
        rideId: sampleRideId,
        reason: CancelReason.other,
      );
      expect(
        params,
        const CancelRideParams(
          rideId: sampleRideId,
          reason: CancelReason.other,
        ),
      );
      expect(params.toString(), 'CancelRideParams(redacted)');
    });
  });

  group('AcceptRide', () {
    for (final failure in [false, true]) {
      test('forwards the driver and result (failure: $failure)', () async {
        final Result<Ride> expected = failure
            ? const Err(NetworkFailure())
            : Ok(sampleRide);
        when(
          () => repository.changeStatus(
            sampleRideId,
            RideStatus.accepted,
            driverId: 'driver-1',
          ),
        ).thenAnswer((_) async => expected);
        final result = await AcceptRide(repository)(
          const AcceptRideParams(rideId: sampleRideId, driverId: 'driver-1'),
        );
        expect(result, same(expected));
      });
    }
    test('parameters compare by value and stay redacted', () {
      const params = AcceptRideParams(rideId: 'r', driverId: 'd');
      expect(params, const AcceptRideParams(rideId: 'r', driverId: 'd'));
      expect(params.toString(), 'AcceptRideParams(redacted)');
    });
  });

  group('RequestRide', () {
    test('returns the created ride', () async {
      when(
        () => repository.requestRide(sampleRequest),
      ).thenAnswer((_) async => Ok(sampleRide));

      final result = await RequestRide(repository)(sampleRequest);

      expect((result as Ok<Ride>).value, sampleRide);
    });

    test('passes a failure through', () async {
      when(
        () => repository.requestRide(sampleRequest),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      final result = await RequestRide(repository)(sampleRequest);

      expect((result as Err<Ride>).failure, const NetworkFailure());
    });
  });

  test('WatchRide follows the ride by id', () async {
    when(
      () => repository.watchRide(sampleRideId),
    ).thenAnswer((_) => Stream.value(Ok(sampleRide)));

    final result = await WatchRide(repository)(sampleRideId).first;

    expect((result as Ok<Ride?>).value, sampleRide);
  });

  group('WatchOpenRideRequests', () {
    const query = OpenRideRequestsQuery(
      center: blueArea,
      rideType: RideType.economy,
    );

    test('follows the open requests of the query', () async {
      when(
        () => repository.watchOpenRequests(query),
      ).thenAnswer((_) => Stream.value(Ok([sampleRide])));

      final result = await WatchOpenRideRequests(repository)(query).first;

      expect((result as Ok<List<Ride>>).value, [sampleRide]);
    });

    test('passes a failure through', () async {
      when(
        () => repository.watchOpenRequests(query),
      ).thenAnswer((_) => Stream.value(const Err(NetworkFailure())));

      final result = await WatchOpenRideRequests(repository)(query).first;

      expect((result as Err<List<Ride>>).failure, const NetworkFailure());
    });
  });
}
