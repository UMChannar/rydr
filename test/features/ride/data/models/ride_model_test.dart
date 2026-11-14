import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../../ride_fixtures.dart';

void main() {
  const reasons = {
    CancelReason.driverTooSlow: 'driver_too_slow',
    CancelReason.plansChanged: 'plans_changed',
    CancelReason.bookedByMistake: 'booked_by_mistake',
    CancelReason.wrongPickup: 'wrong_pickup',
    CancelReason.other: 'other',
  };
  for (final MapEntry(:key, :value) in reasons.entries) {
    test('cancellation reason $value round trips', () {
      final model = RideModel.fromEntity(sampleRide)
          .withStatus(RideStatus.cancelledByRider, cancelReason: key);
      expect(model.toMap()['cancelReason'], value);
      final restored = RideModel.fromMap(model.id, model.toMap());
      expect(restored, model);
      expect(restored.toEntity().cancelReason, key);
      expect(RideModel.fromEntity(restored.toEntity()), model);
      expect(restored.toEntity(), isNot(sampleRide));
    });
  }
  test('absent reason stays absent', () {
    final model = RideModel.fromEntity(sampleRide);
    expect(model.toMap().containsKey('cancelReason'), isFalse);
    expect(RideModel.fromMap(model.id, model.toMap()).cancelReason, isNull);
  });
  test('driverId round trips and survives a status change', () {
    final model = RideModel.fromEntity(
      sampleRide,
    ).withStatus(RideStatus.accepted, driverId: 'driver-1');
    expect(model.toMap()['driverId'], 'driver-1');
    final restored = RideModel.fromMap(model.id, model.toMap());
    expect(restored, model);
    expect(restored.toEntity().driverId, 'driver-1');
    expect(RideModel.fromEntity(restored.toEntity()), model);
    expect(restored.withStatus(RideStatus.driverArriving).driverId, 'driver-1');
  });
  test('absent driverId stays null', () {
    final model = RideModel.fromEntity(sampleRide);
    expect(model.toMap().containsKey('driverId'), isFalse);
    expect(RideModel.fromMap(model.id, model.toMap()).driverId, isNull);
  });
  test('unknown reason is rejected', () {
    final map = RideModel.fromEntity(sampleRide).toMap()
      ..['cancelReason'] = 'unknown';
    expect(
      () => RideModel.fromMap(sampleRideId, map),
      throwsA(isA<ServerException>()),
    );
  });
  RideModel roundTrip(Ride ride) {
    final model = RideModel.fromEntity(ride);
    return RideModel.fromMap(model.id, model.toMap());
  }

  test('a cash ride survives the document round trip', () {
    expect(roundTrip(sampleRide).toEntity(), sampleRide);
  });

  test('a review and tip survive the round trip and a status change', () {
    final ride = completedSampleRide(
      driverReview: DriverReview(
        stars: 4,
        tags: const {DriverTag.polite},
        comment: 'Nice',
        ratedAt: DateTime.utc(2026, 11, 8, 15),
      ),
      tip: 10000,
    );
    final model = RideModel.fromEntity(ride);
    final map = model.toMap();

    expect(map['tip'], 10000);
    expect((map['driverReview']! as Map<String, Object?>)['stars'], 4);
    final restored = RideModel.fromMap(model.id, map);
    expect(restored, model);
    expect(restored.toEntity(), ride);
    expect(ride.totalPaid, 62000);
    final moved = restored.withStatus(RideStatus.completed);
    expect(moved.tip, 10000);
    expect(moved.driverReview, restored.driverReview);
  });

  test('a legacy document without review or tip reads as unrated, tip 0', () {
    final map = RideModel.fromEntity(sampleRide).toMap()
      ..remove('tip')
      ..remove('driverReview');
    final model = RideModel.fromMap(sampleRideId, map);

    expect(model.tip, 0);
    expect(model.driverReview, isNull);
    expect(sampleRide.totalPaid, sampleRide.fare.total);
  });

  test('an unrated ride writes tip 0 and no review', () {
    final map = RideModel.fromEntity(sampleRide).toMap();
    expect(map['tip'], 0);
    expect(map.containsKey('driverReview'), isFalse);
  });

  test('a malformed review makes the ride malformed', () {
    final map = RideModel.fromEntity(sampleRide).toMap()
      ..['driverReview'] = {'stars': 'five'};
    expect(
      () => RideModel.fromMap(sampleRideId, map),
      throwsA(isA<ServerException>()),
    );
  });

  test('a card ride keeps its brand and last four digits', () {
    final ride = Ride(
      id: sampleRide.id,
      riderId: sampleRide.riderId,
      status: RideStatus.cancelledByDriver,
      pickup: sampleRide.pickup,
      dropoff: sampleRide.dropoff,
      rideType: sampleRide.rideType,
      route: sampleRide.route,
      fare: sampleRide.fare,
      paymentMethod: const CardPayment(brand: 'Visa', last4: '4242'),
      requestedAt: sampleRide.requestedAt,
    );

    expect(roundTrip(ride).toEntity(), ride);
  });

  test('a new ride is requested, at the given time, in UTC', () {
    final model = RideModel.fromRequest(
      sampleRequest,
      id: sampleRideId,
      requestedAt: DateTime.utc(2026, 11, 8, 14),
    );

    expect(model.toEntity(), sampleRide);
  });

  test('money is stored in paisa and the id is not a field', () {
    final map = RideModel.fromEntity(sampleRide).toMap();

    expect(map.containsKey('id'), isFalse);
    expect(map['riderId'], sampleRiderId);
    expect((map['fare']! as Map<String, Object?>)['total'], 52000);
    expect(map['status'], 'requested');
    expect(map['paymentMethod'], {'type': 'cash'});
    expect(
      map['requestedAt'],
      DateTime.utc(2026, 11, 8, 14).millisecondsSinceEpoch,
    );
  });

  test('the route is stored as one polyline6 string', () {
    final route =
        RideModel.fromEntity(sampleRide).toMap()['route']!
            as Map<String, Object?>;

    expect(route['points'], isA<String>());
  });

  test('every status is stored in snake_case and reads back', () {
    const stored = {
      RideStatus.requested: 'requested',
      RideStatus.accepted: 'accepted',
      RideStatus.driverArriving: 'driver_arriving',
      RideStatus.driverArrived: 'driver_arrived',
      RideStatus.inProgress: 'in_progress',
      RideStatus.completed: 'completed',
      RideStatus.cancelledByRider: 'cancelled_by_rider',
      RideStatus.cancelledByDriver: 'cancelled_by_driver',
      RideStatus.noDriverFound: 'no_driver_found',
    };
    expect(stored.keys, unorderedEquals(RideStatus.values));
    for (final MapEntry(:key, :value) in stored.entries) {
      final ride = Ride(
        id: sampleRide.id,
        riderId: sampleRide.riderId,
        status: key,
        pickup: sampleRide.pickup,
        dropoff: sampleRide.dropoff,
        rideType: sampleRide.rideType,
        route: sampleRide.route,
        fare: sampleRide.fare,
        paymentMethod: sampleRide.paymentMethod,
        requestedAt: sampleRide.requestedAt,
      );

      expect(RideModel.fromEntity(ride).toMap()['status'], value);
      expect(roundTrip(ride).toEntity().status, key);
    }
  });

  group('a malformed document throws a ServerException', () {
    Map<String, Object?> doc() => RideModel.fromEntity(sampleRide).toMap();

    final cases = <String, Map<String, Object?> Function()>{
      'unknown status': () => doc()..['status'] = 'teleported',
      'camelCase status': () => doc()..['status'] = 'driverArriving',
      'invalid polyline': () =>
          doc()..['route'] = {...(doc()['route']! as Map), 'points': '_'},
      'points as nested lists': () => doc()
        ..['route'] = {
          ...(doc()['route']! as Map),
          'points': [
            [1.0, 2.0],
          ],
        },
      'missing rider': () => doc()..remove('riderId'),
      'missing fare': () => doc()..remove('fare'),
      'unknown payment': () => doc()..['paymentMethod'] = {'type': 'gold'},
      'negative tip': () => doc()..['tip'] = -1,
      'money as text': () =>
          doc()..['fare'] = {...(doc()['fare']! as Map), 'total': '520'},
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () {
        expect(
          () => RideModel.fromMap(sampleRideId, value()),
          throwsA(isA<ServerException>()),
        );
      });
    }
  });

  test('statusOfMap reads just the status, null when absent or unknown', () {
    expect(
      RideModel.statusOfMap({'status': 'driver_arriving'}),
      RideStatus.driverArriving,
    );
    expect(RideModel.statusOfMap({'status': 'teleporting'}), isNull);
    expect(RideModel.statusOfMap({'status': 3}), isNull);
    expect(RideModel.statusOfMap({}), isNull);
  });

  test('toString leaks nothing but the status', () {
    expect(RideModel.fromEntity(sampleRide).toString(), 'RideModel(requested)');
    expect(sampleRide.toString(), 'Ride(requested)');
    expect(sampleRequest.toString(), 'RideRequest(redacted)');
  });

  group('trip timestamps', () {
    final at = DateTime.utc(2026, 11, 8, 14, 5).millisecondsSinceEpoch;
    final base = RideModel.fromEntity(sampleRide);

    test('are absent by default and stay out of the document', () {
      final map = base.toMap();
      expect(map.containsKey('arrivedAt'), isFalse);
      expect(map.containsKey('startedAt'), isFalse);
      expect(map.containsKey('completedAt'), isFalse);
      final entity = RideModel.fromMap(base.id, map).toEntity();
      expect(entity.arrivedAt, isNull);
      expect(entity.startedAt, isNull);
      expect(entity.completedAt, isNull);
    });

    test('round trip through the document and the entity', () {
      final model = RideModel(
        id: base.id,
        riderId: base.riderId,
        status: RideStatus.completed,
        pickup: base.pickup,
        dropoff: base.dropoff,
        rideType: base.rideType,
        route: base.route,
        fare: base.fare,
        paymentMethod: base.paymentMethod,
        requestedAtMs: base.requestedAtMs,
        arrivedAtMs: at,
        startedAtMs: at + 1000,
        completedAtMs: at + 2000,
      );
      final map = model.toMap();
      expect(map['arrivedAt'], at);
      expect(map['startedAt'], at + 1000);
      expect(map['completedAt'], at + 2000);
      final restored = RideModel.fromMap(model.id, map);
      expect(restored, model);
      final entity = restored.toEntity();
      expect(
        entity.arrivedAt,
        DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      );
      expect(RideModel.fromEntity(entity), model);
    });

    test('withReview adds the review and tip and keeps every other field', () {
      final done = base.withStatus(RideStatus.completed, atMs: at);
      const review = DriverReviewModel(stars: 4, ratedAtMs: 9);

      final rated = done.withReview(review, tip: 5000);

      expect(rated.driverReview, review);
      expect(rated.tip, 5000);
      expect(
        rated,
        RideModel(
          id: done.id,
          riderId: done.riderId,
          status: done.status,
          cancelReason: done.cancelReason,
          driverId: done.driverId,
          pickup: done.pickup,
          dropoff: done.dropoff,
          rideType: done.rideType,
          route: done.route,
          fare: done.fare,
          paymentMethod: done.paymentMethod,
          requestedAtMs: done.requestedAtMs,
          arrivedAtMs: done.arrivedAtMs,
          startedAtMs: done.startedAtMs,
          completedAtMs: done.completedAtMs,
          driverReview: review,
          tip: 5000,
        ),
      );
    });

    test('withStatus stamps only the field that matches the status', () {
      final arrived = base.withStatus(RideStatus.driverArrived, atMs: at);
      expect(arrived.arrivedAtMs, at);
      expect(arrived.startedAtMs, isNull);
      expect(arrived.completedAtMs, isNull);

      final started = arrived.withStatus(RideStatus.inProgress, atMs: at + 1);
      expect(started.arrivedAtMs, at);
      expect(started.startedAtMs, at + 1);
      expect(started.completedAtMs, isNull);

      final done = started.withStatus(RideStatus.completed, atMs: at + 2);
      expect(done.arrivedAtMs, at);
      expect(done.startedAtMs, at + 1);
      expect(done.completedAtMs, at + 2);
    });

    test('other statuses and a missing time stamp nothing', () {
      final accepted = base.withStatus(RideStatus.accepted, atMs: at);
      expect(accepted.arrivedAtMs, isNull);
      expect(accepted.startedAtMs, isNull);
      expect(accepted.completedAtMs, isNull);

      final arrived = base.withStatus(RideStatus.driverArrived, atMs: at);
      final cancelled = arrived.withStatus(
        RideStatus.cancelledByRider,
        atMs: at + 9,
      );
      expect(cancelled.arrivedAtMs, at);
      expect(arrived.withStatus(RideStatus.driverArrived).arrivedAtMs, at);
    });
  });
}
