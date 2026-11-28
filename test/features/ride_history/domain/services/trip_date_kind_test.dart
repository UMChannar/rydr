import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride_history/domain/services/trip_date_kind.dart';

void main() {
  // Wednesday 2026-11-18, 00:30 local, so "just after midnight" is covered.
  final now = DateTime(2026, 11, 18, 0, 30);

  final cases = <(String, DateTime, TripDateKind)>[
    ('later today', DateTime(2026, 11, 18, 23, 59), TripDateKind.today),
    ('start of today', DateTime(2026, 11, 18), TripDateKind.today),
    ('a day after today', DateTime(2026, 11, 19, 9), TripDateKind.today),
    (
      '1 ms before today',
      DateTime(2026, 11, 17, 23, 59, 59, 999),
      TripDateKind.yesterday,
    ),
    ('start of yesterday', DateTime(2026, 11, 17), TripDateKind.yesterday),
    (
      '1 ms before yesterday',
      DateTime(2026, 11, 16, 23, 59, 59, 999),
      TripDateKind.thisWeek,
    ),
    ('2 days ago', DateTime(2026, 11, 16, 12), TripDateKind.thisWeek),
    ('6 days ago', DateTime(2026, 11, 12, 8), TripDateKind.thisWeek),
    (
      '1 ms before 6 days ago',
      DateTime(2026, 11, 11, 23, 59, 59, 999),
      TripDateKind.older,
    ),
    ('a month ago', DateTime(2026, 10, 18), TripDateKind.older),
    (
      'a later day in the next month',
      DateTime(2026, 12, 1, 10),
      TripDateKind.today,
    ),
  ];

  for (final (name, time, expected) in cases) {
    test('$name is $expected', () {
      expect(kindOf(time, nowLocal: now), expected);
    });
  }

  test('days are counted across a month boundary', () {
    final firstOfMonth = DateTime(2026, 12, 1, 9);
    expect(
      kindOf(DateTime(2026, 11, 30, 20), nowLocal: firstOfMonth),
      TripDateKind.yesterday,
    );
    expect(
      kindOf(DateTime(2026, 11, 25, 20), nowLocal: firstOfMonth),
      TripDateKind.thisWeek,
    );
    expect(
      kindOf(DateTime(2026, 11, 24, 20), nowLocal: firstOfMonth),
      TripDateKind.older,
    );
  });
}
