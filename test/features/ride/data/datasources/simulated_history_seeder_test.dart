import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/ride/data/datasources/simulated_history_seeder.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/review_policy.dart';
import 'package:rydr/features/ride/domain/services/ride_state_machine.dart';

import '../../../../helpers/fake_clock.dart';

void main() {
  // A local-time "now" keeps the day maths the same in any time zone.
  final nows = {
    'midday': DateTime(2026, 11, 14, 14, 20),
    'just after midnight': DateTime(2026, 11, 14, 0, 30),
    'early morning': DateTime(2026, 11, 14, 9, 10),
  };

  SimulatedHistorySeeder seederAt(DateTime now) {
    var n = 0;
    return SimulatedHistorySeeder(
      factory: SimulatedRequestFactory(
        random: Random(1),
        fareCalculator: const FareCalculator(),
      ),
      clock: FakeClock(now.toUtc()),
      random: Random(1),
      newId: () => 'id-${++n}',
    );
  }

  DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

  void expectBefore(List<RideModel> rides, DateTime now) {
    final nowMs = now.millisecondsSinceEpoch;
    for (final ride in rides) {
      for (final ms in [
        ride.requestedAtMs,
        ride.arrivedAtMs,
        ride.startedAtMs,
        ride.completedAtMs,
        ride.driverReview?.ratedAtMs,
      ]) {
        if (ms != null) expect(ms, lessThan(nowMs), reason: ride.id);
      }
    }
  }

  void expectLegal(RideModel ride) {
    final path = switch (ride.status) {
      RideStatus.completed => [
        RideStatus.requested,
        RideStatus.accepted,
        RideStatus.driverArriving,
        RideStatus.driverArrived,
        RideStatus.inProgress,
        RideStatus.completed,
      ],
      _ => [
        RideStatus.requested,
        RideStatus.accepted,
        RideStatus.cancelledByRider,
      ],
    };
    for (var i = 0; i + 1 < path.length; i++) {
      expect(RideStateMachine.canTransition(path[i], path[i + 1]), isTrue);
    }
    if (ride.status == RideStatus.completed) {
      expect(ride.arrivedAtMs, isNotNull);
      expect(ride.startedAtMs! > ride.arrivedAtMs!, isTrue);
      expect(ride.completedAtMs! > ride.startedAtMs!, isTrue);
    } else {
      expect(ride.cancelReason, isNotNull);
      expect(ride.completedAtMs, isNull);
    }
  }

  for (final MapEntry(:key, :value) in nows.entries) {
    group('at $key', () {
      test('rider history is 8 legal rides of the rider, all in the past', () {
        final rides = seederAt(value).riderHistory('rider-1');

        expect(rides, hasLength(8));
        expect(rides.map((r) => r.riderId).toSet(), {'rider-1'});
        expect(rides.map((r) => r.id).toSet(), hasLength(8));
        for (final ride in rides) {
          expect(ride.status.showsInHistory, isTrue);
          expect(ride.driverId, matches(RegExp(r'^sim-driver-[1-6]$')));
          expectLegal(ride);
        }
        expectBefore(rides, value);
      });

      test('driver history is the driver\'s, legal and in the past', () {
        final rides = seederAt(value).driverHistory('me');

        expect(rides, isNotEmpty);
        expect(rides.map((r) => r.driverId).toSet(), {'me'});
        expect(rides.map((r) => r.id).toSet(), hasLength(rides.length));
        for (final ride in rides) {
          expect(ride.status.showsInHistory, isTrue);
          expectLegal(ride);
        }
        expectBefore(rides, value);
      });
    });
  }

  test('rider history has one cancelled and one unrated ride, tips are '
      'presets and every review is valid', () {
    final rides = seederAt(nows['midday']!).riderHistory('rider-1');

    expect(
      rides.where((r) => r.status == RideStatus.cancelledByRider),
      hasLength(1),
    );
    expect(
      rides.where(
        (r) => r.status == RideStatus.completed && r.driverReview == null,
      ),
      hasLength(1),
    );
    expect(rides.where((r) => r.tip > 0), isNotEmpty);
    for (final ride in rides) {
      expect(ReviewPolicy.tipOptions, contains(ride.tip));
      if (ride.tip > 0) expect(ride.driverReview, isNotNull);
      final stars = ride.driverReview?.stars;
      if (stars != null) expect(stars, inInclusiveRange(1, 5));
    }
  });

  test('completed rider drop-offs make Centaurus Mall the top destination', () {
    final rides = seederAt(nows['midday']!).riderHistory('rider-1');

    final counts = <String, int>{};
    for (final ride in rides.where((r) => r.status == RideStatus.completed)) {
      counts.update(ride.dropoff.name, (n) => n + 1, ifAbsent: () => 1);
    }
    expect(counts, {
      'Centaurus Mall': 3,
      'F-7 Markaz': 2,
      'Faisal Mosque': 1,
      'Giga Mall': 1,
    });
  });

  test('driver trips start inside the shifts and cover seven days', () {
    final now = nows['midday']!;
    final rides = seederAt(
      now,
    ).driverHistory('me').where((r) => r.status == RideStatus.completed);

    final days = <String>{};
    for (final ride in rides) {
      final start = at(ride.requestedAtMs);
      final inShift = SimulatedHistorySeeder.shifts.any(
        (s) => start.hour >= s.startHour && start.hour < s.endHour,
      );
      expect(inShift, isTrue, reason: '$start');
      days.add('${start.year}-${start.month}-${start.day}');
    }
    expect(days, hasLength(SimulatedHistorySeeder.driverDays));
    final perDay = <String, int>{};
    for (final ride in rides) {
      final s = at(ride.requestedAtMs);
      perDay.update('${s.month}-${s.day}', (n) => n + 1, ifAbsent: () => 1);
    }
    for (final MapEntry(:key, :value) in perDay.entries) {
      if (key != '11-14') expect(value, inInclusiveRange(4, 7), reason: key);
    }
  });

  test('driver history has one or two rider cancels', () {
    final rides = seederAt(nows['midday']!).driverHistory('me');

    expect(
      rides.where((r) => r.status == RideStatus.cancelledByRider).length,
      inInclusiveRange(1, 2),
    );
  });

  test('just after midnight leaves today without driver trips', () {
    final now = nows['just after midnight']!;
    final rides = seederAt(now).driverHistory('me');

    final today = rides.where((r) {
      final d = at(r.requestedAtMs);
      return d.day == now.day && d.month == now.month;
    });
    expect(today, isEmpty);
  });
}
