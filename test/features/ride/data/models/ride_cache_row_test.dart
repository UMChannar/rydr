import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_cache_row.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../../ride_fixtures.dart';
import '../../ride_history_fixtures.dart';

void main() {
  final rated = historyModel(
    review: const DriverReviewModel(
      stars: 4,
      tags: {DriverTag.polite, DriverTag.cleanCar},
      comment: 'Smooth ride',
      ratedAtMs: 5000,
    ),
    tip: 10000,
  );

  test('a rated ride round trips with its review and tip', () {
    final row = RideCacheRow.fromModel(rated, cachedAtMs: 9);

    expect(RideCacheRow.toModel(row), rated);
    expect(row['tip'], 10000);
    expect(row['cached_at'], 9);
  });

  test('money is integer paisa and booleans are 0 or 1', () {
    final row = RideCacheRow.fromModel(rated, cachedAtMs: 0);

    expect(row['fare_total'], isA<int>());
    expect(row['fare_total'], rated.fare.total);
    expect(row['minimum_applied'], anyOf(0, 1));
  });

  test('an unrated, driverless, cancelled ride round trips', () {
    final cancelled = RideModel.fromEntity(
      sampleRide,
    ).withStatus(RideStatus.cancelledByRider, cancelReason: CancelReason.other);
    final row = RideCacheRow.fromModel(cancelled, cachedAtMs: 0);

    expect(row['driver_review'], isNull);
    expect(row['driver_id'], isNull);
    expect(RideCacheRow.toModel(row), cancelled);
  });

  test('a card payment and every timestamp round trip', () {
    final base = historyModel();
    final model = RideModel(
      id: base.id,
      riderId: base.riderId,
      status: RideStatus.completed,
      driverId: 'driver-1',
      pickup: base.pickup,
      dropoff: base.dropoff,
      rideType: base.rideType,
      route: base.route,
      fare: base.fare,
      paymentMethod: const CardPayment(brand: 'visa', last4: '4242'),
      requestedAtMs: 1,
      arrivedAtMs: 2,
      startedAtMs: 3,
      completedAtMs: 4,
    );

    expect(
      RideCacheRow.toModel(RideCacheRow.fromModel(model, cachedAtMs: 0)),
      model,
    );
  });

  for (final column in ['pickup', 'route', 'payment_method', 'driver_review']) {
    test('broken JSON in $column is a CacheException', () {
      final row = RideCacheRow.fromModel(rated, cachedAtMs: 0)
        ..[column] = '{not json';

      expect(() => RideCacheRow.toModel(row), throwsA(isA<CacheException>()));
    });
  }

  test('an unknown status is a CacheException', () {
    final row = RideCacheRow.fromModel(rated, cachedAtMs: 0)
      ..['status'] = 'flying';

    expect(() => RideCacheRow.toModel(row), throwsA(isA<CacheException>()));
  });

  test('a row without a required column is a CacheException', () {
    final row = RideCacheRow.fromModel(rated, cachedAtMs: 0)..remove('route');

    expect(() => RideCacheRow.toModel(row), throwsA(isA<CacheException>()));
  });
}
