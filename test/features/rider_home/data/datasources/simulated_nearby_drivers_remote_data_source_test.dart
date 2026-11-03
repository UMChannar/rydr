import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/data/datasources/simulated_nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/data/models/nearby_driver_model.dart';

void main() {
  const center = AppConstants.defaultMapCenter;

  SimulatedNearbyDriversRemoteDataSource source() =>
      SimulatedNearbyDriversRemoteDataSource(
        random: Random(1),
      );

  test(
    'emits six drivers at once, near the centre, with every ride type',
    () async {
      final first = await source().watchNearbyDrivers(center).first;

      expect(first, hasLength(6));
      expect(first.map((d) => d.id).toSet(), hasLength(6));
      expect(first.map((d) => d.rideType).toSet(), RideType.values.toSet());
      for (final driver in first) {
        final distance = GeoMath.distanceMeters(
          center,
          driver.toEntity().position,
        );
        expect(distance, inInclusiveRange(290, 1510));
      }
    },
  );

  test('drivers move on every tick and stay inside the area', () {
    fakeAsync((async) {
      final snapshots = <List<NearbyDriverModel>>[];
      final subscription = source()
          .watchNearbyDrivers(center)
          .listen(
            snapshots.add,
          );
      async.elapse(const Duration(seconds: 2) * 100);
      subscription.cancel();

      expect(snapshots, hasLength(101));
      expect(
        snapshots[1].first.latitude != snapshots[0].first.latitude ||
            snapshots[1].first.longitude != snapshots[0].first.longitude,
        isTrue,
      );
      for (final snapshot in snapshots) {
        for (final driver in snapshot) {
          expect(
            GeoMath.distanceMeters(center, driver.toEntity().position),
            lessThan(1600),
          );
          expect(driver.heading, inInclusiveRange(0, 360));
        }
      }
    });
  });

  test('cancelling the subscription stops the ticking', () {
    fakeAsync((async) {
      var count = 0;
      final subscription = source().watchNearbyDrivers(center).listen((_) {
        count++;
      });
      async.elapse(const Duration(seconds: 10));
      subscription.cancel();
      final atCancel = count;
      async.elapse(const Duration(seconds: 10));
      expect(count, atCancel);
      expect(atCancel, greaterThan(1));
    });
  });
}
