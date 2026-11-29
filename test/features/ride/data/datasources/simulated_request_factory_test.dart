import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../../../booking/booking_fixtures.dart';

void main() {
  final requestedAt = DateTime.utc(2026, 11, 14, 9);
  late SimulatedRequestFactory factory;

  setUp(
    () => factory = SimulatedRequestFactory(
      random: Random(1),
      fareCalculator: const FareCalculator(),
    ),
  );

  for (final type in RideType.values) {
    test('builds a requested cash ${type.name} ride near the point', () {
      for (var i = 0; i < 25; i++) {
        final ride = factory.build(
          id: 'r$i',
          near: blueArea,
          rideType: type,
          requestedAt: requestedAt,
        );
        final toPickup = GeoMath.distanceMeters(
          blueArea,
          ride.pickup.coordinates,
        );
        final trip = GeoMath.distanceMeters(
          ride.pickup.coordinates,
          ride.dropoff.coordinates,
        );

        expect(ride.id, 'r$i');
        expect(ride.status, RideStatus.requested);
        expect(ride.rideType, type);
        expect(ride.paymentMethod, const CashPayment());
        expect(ride.riderId, 'sim-rider-${i + 1}');
        expect(ride.requestedAtMs, requestedAt.millisecondsSinceEpoch);
        expect(toPickup, inInclusiveRange(399, 2501));
        expect(trip, inInclusiveRange(2499, 8001));
        expect(ride.route.points, [
          ride.pickup.coordinates,
          ride.dropoff.coordinates,
        ]);
        expect(ride.route.distanceMeters, (trip * 1.3).round());
        expect(
          ride.route.durationSeconds,
          closeTo(ride.route.distanceMeters / (30000 / 3600), 1),
        );
        expect(
          ride.fare,
          const FareCalculator().calculate(
            distanceMeters: ride.route.distanceMeters,
            durationSeconds: ride.route.durationSeconds,
            rate: FareConfig.defaults.rateFor(type),
          ),
        );
      }
    });
  }

  test('the same seed builds the same ride', () {
    SimulatedRequestFactory seeded() => SimulatedRequestFactory(
      random: Random(7),
      fareCalculator: const FareCalculator(),
    );
    RideModel build(SimulatedRequestFactory f) => f.build(
      id: 'a',
      near: blueArea,
      rideType: RideType.economy,
      requestedAt: requestedAt,
    );

    expect(build(seeded()), build(seeded()));
  });

  test('pickup and drop-off never share a place name', () {
    final factory = SimulatedRequestFactory(
      random: Random(3),
      fareCalculator: const FareCalculator(),
    );
    final dropoffNames = <String>{};

    for (var i = 0; i < 200; i++) {
      final ride = factory.build(
        id: 'r$i',
        near: blueArea,
        rideType: RideType.economy,
        requestedAt: requestedAt,
      );
      expect(ride.pickup.name, isNot(ride.dropoff.name), reason: 'ride $i');
      dropoffNames.add(ride.dropoff.name);
    }

    // Every seed name still turns up as a drop-off, so the skip does not
    // shrink the pool.
    expect(dropoffNames, hasLength(8));
  });

  group('dropoffPlace', () {
    RideModel build(SimulatedRequestFactory f, {int? dropoffPlace}) => f.build(
      id: 'a',
      near: blueArea,
      rideType: RideType.economy,
      requestedAt: requestedAt,
      dropoffPlace: dropoffPlace,
    );

    test('sets the drop-off name and never shares it with the pickup', () {
      const names = [
        'Centaurus Mall',
        'Faisal Mosque',
        'Pakistan Monument',
        'Serena Hotel',
        'F-7 Markaz',
        'Safa Gold Mall',
        'Giga Mall',
        'Islamabad Club',
      ];
      for (var index = 0; index < 20; index++) {
        final ride = build(factory, dropoffPlace: index);

        expect(ride.dropoff.name, names[index % names.length]);
        expect(ride.pickup.name, isNot(ride.dropoff.name));
      }
    });

    test('null keeps the old draws', () {
      SimulatedRequestFactory seeded() => SimulatedRequestFactory(
        random: Random(7),
        fareCalculator: const FareCalculator(),
      );

      expect(build(seeded()), build(seeded(), dropoffPlace: null));
    });
  });
}
