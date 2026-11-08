import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/promo.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

void main() {
  const calculator = FareCalculator();
  final config = FareConfig.defaults;

  group('the design example (6.4 km, 18 min)', () {
    for (final (type, rupees) in [
      (RideType.bike, 240),
      (RideType.economy, 520),
      (RideType.comfort, 780),
    ]) {
      test('${type.name} costs Rs $rupees', () {
        final result = calculator.calculate(
          distanceMeters: 6400,
          durationSeconds: 1080,
          rate: config.rateFor(type),
        );

        expect(result.fare, rupees * 100);
        expect(result.total, rupees * 100);
        expect(result.discount, 0);
        expect(result.minimumApplied, isFalse);
      });
    }

    test('exposes the parts of the economy fare', () {
      final result = calculator.calculate(
        distanceMeters: 6400,
        durationSeconds: 1080,
        rate: config.rateFor(RideType.economy),
      );

      expect(result.baseFare, 12000);
      expect(result.distanceCharge, 28800);
      expect(result.timeCharge, 10800);
      expect(result.subtotal, 51600);
      expect(result.fare, 52000);
    });
  });

  group('minimum fare', () {
    test('a short trip is raised to the minimum', () {
      final result = calculator.calculate(
        distanceMeters: 500,
        durationSeconds: 120,
        rate: config.rateFor(RideType.economy),
      );

      expect(result.subtotal, 12000 + 2250 + 1200);
      expect(result.minimumApplied, isTrue);
      expect(result.fare, 20000);
    });

    test('zero distance and time cost the minimum', () {
      final result = calculator.calculate(
        distanceMeters: 0,
        durationSeconds: 0,
        rate: config.rateFor(RideType.bike),
      );

      expect(result.subtotal, 6000);
      expect(result.minimumApplied, isTrue);
      expect(result.fare, 10000);
    });
  });

  group('rounding to Rs 10', () {
    const rate = RideTypeRate(
      baseFare: 0,
      perKm: 1000,
      perMinute: 0,
      minimumFare: 0,
    );

    for (final (meters, expected) in [
      (1494, 1000), // 1494 paisa rounds down
      (1500, 2000), // exactly halfway rounds up
      (2499, 2000),
      (2500, 3000),
      (4, 0),
    ]) {
      test('$meters paisa becomes $expected', () {
        final result = calculator.calculate(
          distanceMeters: meters,
          durationSeconds: 0,
          rate: rate,
        );

        expect(result.fare, expected);
      });
    }
  });

  group('charges round half up', () {
    const rate = RideTypeRate(
      baseFare: 0,
      perKm: 1,
      perMinute: 1,
      minimumFare: 0,
    );

    test('distance 499 m is 0 and 500 m is 1 paisa', () {
      expect(
        calculator
            .calculate(distanceMeters: 499, durationSeconds: 0, rate: rate)
            .distanceCharge,
        0,
      );
      expect(
        calculator
            .calculate(distanceMeters: 500, durationSeconds: 0, rate: rate)
            .distanceCharge,
        1,
      );
    });

    test('time 29 s is 0 and 30 s is 1 paisa', () {
      expect(
        calculator
            .calculate(distanceMeters: 0, durationSeconds: 29, rate: rate)
            .timeCharge,
        0,
      );
      expect(
        calculator
            .calculate(distanceMeters: 0, durationSeconds: 30, rate: rate)
            .timeCharge,
        1,
      );
    });
  });

  group('promo', () {
    final economy = config.rateFor(RideType.economy);

    FareBreakdown run(Promo? promo) => calculator.calculate(
      distanceMeters: 6400,
      durationSeconds: 1080,
      rate: economy,
      promo: promo,
    );

    test('a flat promo takes its amount off', () {
      final result = run(const FlatPromo(5000));

      expect(result.fare, 52000);
      expect(result.discount, 5000);
      expect(result.total, 47000);
    });

    test('a flat promo larger than the fare brings it to zero', () {
      final result = run(const FlatPromo(99999));

      expect(result.discount, 52000);
      expect(result.total, 0);
    });

    test('15% of Rs 520 takes Rs 78 off', () {
      final result = run(const PercentPromo(15));

      expect(result.discount, 7800);
      expect(result.total, 44200);
    });

    test('100% makes the ride free', () {
      final result = run(const PercentPromo(100));

      expect(result.total, 0);
    });

    test('the promo applies after the minimum fare', () {
      final result = calculator.calculate(
        distanceMeters: 0,
        durationSeconds: 0,
        rate: economy,
        promo: const PercentPromo(50),
      );

      expect(result.fare, 20000);
      expect(result.total, 10000);
    });
  });

  group('invalid input', () {
    final rate = config.rateFor(RideType.economy);

    test('a negative distance throws', () {
      expect(
        () => calculator.calculate(
          distanceMeters: -1,
          durationSeconds: 0,
          rate: rate,
        ),
        throwsArgumentError,
      );
    });

    test('a negative duration throws', () {
      expect(
        () => calculator.calculate(
          distanceMeters: 0,
          durationSeconds: -1,
          rate: rate,
        ),
        throwsArgumentError,
      );
    });

    for (final promo in const <Promo>[
      FlatPromo(0),
      FlatPromo(-5),
      PercentPromo(0),
      PercentPromo(101),
      PercentPromo(-10),
    ]) {
      test('$promo throws', () {
        expect(
          () => calculator.calculate(
            distanceMeters: 1000,
            durationSeconds: 60,
            rate: rate,
            promo: promo,
          ),
          throwsArgumentError,
        );
      });
    }
  });
}
