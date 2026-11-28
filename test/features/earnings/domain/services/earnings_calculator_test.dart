import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/services/earnings_calculator.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';

import '../../earnings_fixtures.dart';

void main() {
  const calculator = EarningsCalculator(DriverPayoutCalculator());
  // Rs 520 pays the driver Rs 442 after the Rs 78 commission.
  const keeps520 = 44200;

  final nowLocal = DateTime(2026, 11, 28, 15);
  final now = nowLocal.toUtc();
  final todayStart = DateTime(2026, 11, 28);
  final tomorrowStart = DateTime(2026, 11, 29);
  const oneMs = Duration(milliseconds: 1);

  const today = EarningsPeriod.today;

  group('windowFor', () {
    final cases = <(String, EarningsPeriod, DateTime, DateTime, DateTime)>[
      (
        'today at 00:00',
        EarningsPeriod.today,
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      ),
      (
        'today at 23:59',
        EarningsPeriod.today,
        DateTime(2026, 11, 28, 23, 59),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      ),
      (
        'last 7 days at 00:00',
        EarningsPeriod.last7Days,
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 22),
        DateTime(2026, 11, 29),
      ),
      (
        'last 7 days at 23:59',
        EarningsPeriod.last7Days,
        DateTime(2026, 11, 28, 23, 59),
        DateTime(2026, 11, 22),
        DateTime(2026, 11, 29),
      ),
      (
        'last 7 days across a month',
        EarningsPeriod.last7Days,
        DateTime(2026, 12, 3, 12),
        DateTime(2026, 11, 27),
        DateTime(2026, 12, 4),
      ),
      (
        'last 7 days across a year',
        EarningsPeriod.last7Days,
        DateTime(2027, 1, 2, 12),
        DateTime(2026, 12, 27),
        DateTime(2027, 1, 3),
      ),
    ];
    for (final (name, period, at, start, end) in cases) {
      test(name, () {
        final window = calculator.windowFor(period, nowLocal: at);
        expect(window.start, start);
        expect(window.end, end);
      });
    }
  });

  group('summarize trips', () {
    final edges = <(String, DateTime, int)>[
      ('at the start of today', todayStart, 1),
      ('1 ms before today', todayStart.subtract(oneMs), 0),
      ('1 ms before tomorrow', tomorrowStart.subtract(oneMs), 1),
      ('exactly tomorrow', tomorrowStart, 0),
    ];
    for (final (name, at, counted) in edges) {
      test('a trip completed $name counts for today: $counted', () {
        final summary = calculator.summarize(
          trips: [tripOf(completedAtLocal: at)],
          sessions: const [],
          period: today,
          now: now,
        );
        expect(summary.trips, counted);
        expect(summary.earnings, counted * keeps520);
      });
    }

    test('a trip 1 ms before today still counts in the last 7 days', () {
      final summary = calculator.summarize(
        trips: [tripOf(completedAtLocal: todayStart.subtract(oneMs))],
        sessions: const [],
        period: EarningsPeriod.last7Days,
        now: now,
      );
      expect(summary.trips, 1);
    });

    test('the 7 day window starts 6 days back and excludes day 7', () {
      final summary = calculator.summarize(
        trips: [
          tripOf(id: 'in', completedAtLocal: DateTime(2026, 11, 22)),
          tripOf(
            id: 'out',
            completedAtLocal: DateTime(2026, 11, 22).subtract(oneMs),
          ),
        ],
        sessions: const [],
        period: EarningsPeriod.last7Days,
        now: now,
      );
      expect(summary.trips, 1);
    });

    test(
      'cancelled trips and trips without a completion time are left out',
      () {
        final summary = calculator.summarize(
          trips: [
            tripOf(
              id: 'a',
              status: RideStatus.cancelledByRider,
              completedAtLocal: DateTime(2026, 11, 28, 10),
            ),
            tripOf(id: 'b'),
          ],
          sessions: const [],
          period: today,
          now: now,
        );
        expect(summary.trips, 0);
        expect(summary.earnings, 0);
        expect(summary.averageFare, isNull);
      },
    );

    test('a tip is added without any commission', () {
      final summary = calculator.summarize(
        trips: [
          tripOf(completedAtLocal: DateTime(2026, 11, 28, 10), tip: 10000),
        ],
        sessions: const [],
        period: today,
        now: now,
      );
      expect(summary.earnings, keeps520 + 10000);
    });

    test('earnings add up over several trips', () {
      final summary = calculator.summarize(
        trips: [
          tripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 28, 9)),
          tripOf(
            id: 'b',
            completedAtLocal: DateTime(2026, 11, 28, 11),
            total: 20000,
            tip: 5000,
          ),
        ],
        sessions: const [],
        period: today,
        now: now,
      );
      // Rs 200 less Rs 30 commission, plus the tip.
      expect(summary.earnings, keeps520 + 17000 + 5000);
      expect(summary.trips, 2);
    });

    final averages = <(String, List<int>, int?)>[
      ('no trips', const [], null),
      ('one trip', const [52000], 52000),
      ('an exact mean', const [10000, 20000], 15000),
      ('a half rounds up', const [10000, 10001], 10001),
      ('below a half rounds down', const [10000, 10000, 10001], 10000),
      ('two thirds rounds up', const [10000, 10001, 10001], 10001),
    ];
    for (final (name, totals, expected) in averages) {
      test('average fare: $name', () {
        final summary = calculator.summarize(
          trips: [
            for (var i = 0; i < totals.length; i++)
              tripOf(
                id: 't$i',
                total: totals[i],
                completedAtLocal: DateTime(2026, 11, 28, 8 + i),
              ),
          ],
          sessions: const [],
          period: today,
          now: now,
        );
        expect(summary.averageFare, expected);
      });
    }
  });

  group('summarize online time', () {
    Duration online(
      List<(DateTime, DateTime?)> sessions, {
      EarningsPeriod period = EarningsPeriod.today,
      DateTime? at,
    }) => calculator
        .summarize(
          trips: const [],
          sessions: [for (final (s, e) in sessions) sessionOf(s, e)],
          period: period,
          now: at ?? now,
        )
        .online;

    test('sums closed sessions', () {
      expect(
        online([
          (DateTime(2026, 11, 28, 9), DateTime(2026, 11, 28, 10, 30)),
          (DateTime(2026, 11, 28, 12), DateTime(2026, 11, 28, 12, 15)),
        ]),
        const Duration(hours: 1, minutes: 45),
      );
    });

    test('an open session counts up to now', () {
      expect(
        online([(DateTime(2026, 11, 28, 13), null)]),
        const Duration(hours: 2),
      );
    });

    test('a session spanning midnight is split between the days', () {
      final session = (DateTime(2026, 11, 27, 22), DateTime(2026, 11, 28, 1));
      expect(online([session]), const Duration(hours: 1));
      expect(
        online([session], period: EarningsPeriod.last7Days),
        const Duration(hours: 3),
      );
    });

    test('a session that ended before the window adds nothing', () {
      expect(
        online([
          (DateTime(2026, 11, 20, 9), DateTime(2026, 11, 20, 12)),
        ], period: EarningsPeriod.last7Days),
        Duration.zero,
      );
    });

    test('a session is never counted past now', () {
      expect(
        online([(DateTime(2026, 11, 28, 14), DateTime(2026, 11, 28, 18))]),
        const Duration(hours: 1),
      );
    });

    test('an open session running since yesterday counts today from 00:00', () {
      expect(
        online([(DateTime(2026, 11, 27, 20), null)]),
        const Duration(hours: 15),
      );
    });
  });

  group('daily', () {
    test('has 7 entries, oldest first, ending today', () {
      final days = calculator.daily(trips: const [], now: now);
      expect(days, hasLength(7));
      expect(days.first.day, DateTime(2026, 11, 22));
      expect(days.last.day, todayStart);
      expect(days.every((d) => d.earnings == 0), isTrue);
    });

    test('puts each trip on its local day, edges included', () {
      final days = calculator.daily(
        trips: [
          tripOf(id: 'a', completedAtLocal: todayStart),
          tripOf(id: 'b', completedAtLocal: todayStart.subtract(oneMs)),
          tripOf(
            id: 'c',
            completedAtLocal: DateTime(2026, 11, 22),
            tip: 5000,
          ),
          tripOf(
            id: 'd',
            completedAtLocal: DateTime(2026, 11, 22).subtract(oneMs),
          ),
          tripOf(
            id: 'e',
            status: RideStatus.cancelledByDriver,
            completedAtLocal: DateTime(2026, 11, 25, 10),
          ),
        ],
        now: now,
      );
      expect(days.map((d) => d.earnings).toList(), [
        keeps520 + 5000,
        0,
        0,
        0,
        0,
        keeps520,
        keeps520,
      ]);
    });
  });

  group('averageRating', () {
    test('is null when nothing is rated', () {
      expect(calculator.averageRating(const []), isNull);
      expect(
        calculator.averageRating([tripOf(completedAtLocal: nowLocal)]),
        isNull,
      );
    });

    test('is the mean of the rated trips only', () {
      expect(
        calculator.averageRating([
          tripOf(id: 'a', completedAtLocal: nowLocal, stars: 5),
          tripOf(id: 'b', completedAtLocal: nowLocal, stars: 4),
          tripOf(id: 'c', completedAtLocal: nowLocal),
          tripOf(id: 'd', completedAtLocal: nowLocal, stars: 4),
        ]),
        closeTo(13 / 3, 1e-9),
      );
    });
  });
}
