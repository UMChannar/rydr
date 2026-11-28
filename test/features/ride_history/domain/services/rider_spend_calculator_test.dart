import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/entities/rider_spend_summary.dart';
import 'package:rydr/features/ride_history/domain/services/rider_spend_calculator.dart';

import '../../rider_dashboard_fixtures.dart';

void main() {
  const calculator = RiderSpendCalculator();
  final nowLocal = DateTime(2026, 11, 28, 15);

  RiderSpendSummary summarize(List<Ride> rides, {DateTime? at}) =>
      calculator.summarize(rides, now: (at ?? nowLocal).toUtc());

  Place place(String name, [String address = 'Road', String id = 'p']) => Place(
    id: id,
    name: name,
    address: address,
    coordinates: const Coordinates(33.7, 73.1),
  );

  group('the 30-day window', () {
    final cases = <String, (DateTime, int)>{
      '00:00 on day -29 is in': (DateTime(2026, 10, 30), 1),
      '1 ms before day -29 is out': (
        DateTime(2026, 10, 30).subtract(const Duration(milliseconds: 1)),
        0,
      ),
      '23:59:59.999 today is in': (DateTime(2026, 11, 28, 23, 59, 59, 999), 1),
      'midnight tomorrow is out': (DateTime(2026, 11, 29), 0),
    };
    for (final MapEntry(:key, value: (at, trips)) in cases.entries) {
      test(key, () {
        final summary = summarize([riderTripOf(completedAtLocal: at)]);

        expect(summary.trips, trips);
        expect(summary.spent, trips * 52000);
      });
    }
  });

  group('what counts', () {
    test('spend is the sum of fare and tip of completed rides', () {
      final summary = summarize([
        riderTripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 28, 9)),
        riderTripOf(
          id: 'b',
          completedAtLocal: DateTime(2026, 11, 27, 9),
          total: 30000,
          tip: 5000,
        ),
      ]);

      expect(summary.spent, 52000 + 35000);
      expect(summary.trips, 2);
    });

    test('cancelled rides and a completed ride without a time are skipped', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          status: RideStatus.cancelledByRider,
          completedAtLocal: DateTime(2026, 11, 28, 9),
        ),
        riderTripOf(id: 'b'),
      ]);

      expect(summary.spent, 0);
      expect(summary.trips, 0);
      expect(summary.topRideType, isNull);
      expect(summary.topDestinations, isEmpty);
    });

    test('empty input gives zeros and a zero-filled week', () {
      final summary = summarize(const []);

      expect(summary.spent, 0);
      expect(summary.trips, 0);
      expect(summary.daily, hasLength(7));
      expect(summary.daily.every((d) => d.amount == 0), isTrue);
      expect(summary.topRideType, isNull);
      expect(summary.topDestinations, isEmpty);
    });
  });

  group('daily', () {
    test('has 7 entries, oldest first, today last, zero-filled', () {
      final summary = summarize([
        riderTripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 28, 9)),
        riderTripOf(id: 'b', completedAtLocal: DateTime(2026, 11, 28, 20)),
        riderTripOf(
          id: 'c',
          completedAtLocal: DateTime(2026, 11, 22),
          total: 10000,
        ),
        riderTripOf(id: 'd', completedAtLocal: DateTime(2026, 11, 21, 23)),
      ]);

      expect(summary.daily.map((d) => d.day), [
        for (var i = 22; i <= 28; i++) DateTime(2026, 11, i),
      ]);
      expect(summary.daily.map((d) => d.amount), [
        10000,
        0,
        0,
        0,
        0,
        0,
        104000,
      ]);
      // Day -7 is outside the chart but inside the 30 days.
      expect(summary.spent, 10000 + 104000 + 52000);
      expect(summary.trips, 4);
    });

    test('crosses a month boundary', () {
      final summary = summarize(
        [
          riderTripOf(id: 'a', completedAtLocal: DateTime(2026, 12, 31, 12)),
          riderTripOf(id: 'b', completedAtLocal: DateTime(2027, 1, 2, 8)),
        ],
        at: DateTime(2027, 1, 3, 10),
      );

      expect(summary.daily.first.day, DateTime(2026, 12, 28));
      expect(summary.daily.last.day, DateTime(2027, 1, 3));
      expect(summary.daily[3].amount, 52000);
      expect(summary.daily[5].amount, 52000);
      expect(summary.trips, 2);
    });

    test('the window start crosses a year boundary', () {
      final summary = summarize(
        [
          riderTripOf(id: 'in', completedAtLocal: DateTime(2026, 12, 5)),
          riderTripOf(id: 'out', completedAtLocal: DateTime(2026, 12, 4, 23)),
        ],
        at: DateTime(2027, 1, 3, 10),
      );

      expect(summary.trips, 1);
    });

    test('February in a leap year', () {
      final summary = summarize(
        [riderTripOf(completedAtLocal: DateTime(2028, 2, 29, 9))],
        at: DateTime(2028, 3, 1, 10),
      );

      expect(summary.daily[5].day, DateTime(2028, 2, 29));
      expect(summary.daily[5].amount, 52000);
    });
  });

  group('top ride type', () {
    test('is the most used one', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: DateTime(2026, 11, 20),
          rideType: RideType.bike,
        ),
        riderTripOf(id: 'b', completedAtLocal: DateTime(2026, 11, 21)),
        riderTripOf(id: 'c', completedAtLocal: DateTime(2026, 11, 22)),
      ]);

      expect(summary.topRideType?.rideType, RideType.economy);
      expect(summary.topRideType?.trips, 2);
    });

    test('a tie goes to the most recent trip', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: DateTime(2026, 11, 25),
          rideType: RideType.bike,
        ),
        riderTripOf(id: 'b', completedAtLocal: DateTime(2026, 11, 20)),
      ]);

      expect(summary.topRideType?.rideType, RideType.bike);
    });

    test('a tie on the same instant goes to enum order', () {
      final at = DateTime(2026, 11, 25);
      final summary = summarize([
        riderTripOf(id: 'a', completedAtLocal: at, rideType: RideType.comfort),
        riderTripOf(id: 'b', completedAtLocal: at, rideType: RideType.bike),
      ]);

      expect(summary.topRideType?.rideType, RideType.bike);
    });
  });

  group('top destinations', () {
    final at = DateTime(2026, 11, 20);

    test('group by name and address, ignoring case and whitespace', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: at,
          dropoff: place('Centaurus Mall', 'Jinnah Avenue', 'geo:1'),
        ),
        riderTripOf(
          id: 'b',
          completedAtLocal: at,
          dropoff: place(' centaurus mall ', 'JINNAH AVENUE ', 'geo:2'),
        ),
      ]);

      expect(summary.topDestinations, hasLength(1));
      expect(summary.topDestinations.single.trips, 2);
    });

    test('the same name at another address stays separate', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: at,
          dropoff: place('Cafe', 'F-7'),
        ),
        riderTripOf(
          id: 'b',
          completedAtLocal: at,
          dropoff: place('Cafe', 'F-8'),
        ),
      ]);

      expect(summary.topDestinations, hasLength(2));
    });

    test('keep the top 3, most visited first', () {
      final summary = summarize([
        for (var i = 0; i < 5; i++)
          for (var k = 0; k <= i; k++)
            riderTripOf(
              id: 'r$i-$k',
              completedAtLocal: at,
              dropoff: place('Place $i'),
            ),
      ]);

      expect(summary.topDestinations.map((d) => d.place.name), [
        'Place 4',
        'Place 3',
        'Place 2',
      ]);
      expect(summary.topDestinations.map((d) => d.trips), [5, 4, 3]);
    });

    test('a tie goes to the most recent visit and shows the latest place', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: DateTime(2026, 11, 10),
          dropoff: place('Old'),
        ),
        riderTripOf(
          id: 'b',
          completedAtLocal: DateTime(2026, 11, 5),
          dropoff: place('Mall', 'Road', 'first'),
        ),
        riderTripOf(
          id: 'c',
          completedAtLocal: DateTime(2026, 11, 15),
          dropoff: place('MALL', 'road', 'latest'),
        ),
        riderTripOf(
          id: 'd',
          completedAtLocal: DateTime(2026, 11, 12),
          dropoff: place('Old'),
        ),
      ]);

      // Both have 2 trips; Mall was last visited on the 15th.
      expect(summary.topDestinations.first.place.id, 'latest');
      expect(summary.topDestinations.first.place.name, 'MALL');
      expect(summary.topDestinations.last.place.name, 'Old');
    });

    test('a visit that is not the newest keeps the newest place', () {
      final summary = summarize([
        riderTripOf(
          id: 'a',
          completedAtLocal: DateTime(2026, 11, 15),
          dropoff: place('Mall', 'Road', 'latest'),
        ),
        riderTripOf(
          id: 'b',
          completedAtLocal: DateTime(2026, 11, 5),
          dropoff: place('Mall', 'Road', 'older'),
        ),
      ]);

      expect(summary.topDestinations.single.place.id, 'latest');
    });
  });

  test('toString redacts the destinations', () {
    final summary = summarize([
      riderTripOf(
        completedAtLocal: DateTime(2026, 11, 20),
        dropoff: place('Secret Place'),
      ),
    ]);

    expect(summary.toString(), isNot(contains('Secret')));
    expect(
      summary.topDestinations.single.toString(),
      isNot(contains('Secret')),
    );
  });
}
