import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';
import 'package:rydr/features/ride_history/domain/services/driver_trips_filter.dart';

import '../../../earnings/earnings_fixtures.dart';

void main() {
  final done = tripOf(id: 'done', completedAtLocal: DateTime(2026, 11, 18, 9));
  final byRider = tripOf(id: 'rider', status: RideStatus.cancelledByRider);
  final byDriver = tripOf(id: 'driver', status: RideStatus.cancelledByDriver);
  final noDriver = tripOf(id: 'none', status: RideStatus.noDriverFound);
  final all = [done, byRider, byDriver, noDriver];

  const table = <(TripFilter, List<String>)>[
    (TripFilter.all, ['done', 'rider', 'driver', 'none']),
    (TripFilter.completed, ['done']),
    (TripFilter.cancelled, ['rider', 'driver']),
  ];

  for (final (filter, ids) in table) {
    test('$filter keeps $ids', () {
      expect(
        DriverTripsFilter.apply(all, filter).map((t) => t.id).toList(),
        ids,
      );
    });
  }

  test('an empty list stays empty', () {
    expect(DriverTripsFilter.apply(const [], TripFilter.completed), isEmpty);
  });

  group('byDay', () {
    test('groups by local day, newest day and trip first', () {
      final a = tripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 18, 9));
      final b = tripOf(id: 'b', completedAtLocal: DateTime(2026, 11, 18, 18));
      final c = tripOf(
        id: 'c',
        completedAtLocal: DateTime(2026, 11, 17, 23, 59),
      );
      final days = DriverTripsFilter.byDay([a, c, b]);

      expect(days.map((d) => d.day), [
        DateTime(2026, 11, 18),
        DateTime(2026, 11, 17),
      ]);
      expect(days[0].rides.map((t) => t.id), ['b', 'a']);
      expect(days[1].rides.map((t) => t.id), ['c']);
    });

    test('a cancelled trip falls on the day it was requested', () {
      final cancelled = tripOf(id: 'x', status: RideStatus.cancelledByRider);
      final days = DriverTripsFilter.byDay([cancelled]);

      expect(days, hasLength(1));
      expect(
        days.single.day,
        DateTime(
          cancelled.requestedAt.toLocal().year,
          cancelled.requestedAt.toLocal().month,
          cancelled.requestedAt.toLocal().day,
        ),
      );
    });

    test('no trips gives no days', () {
      expect(DriverTripsFilter.byDay(const []), isEmpty);
    });
  });
}
