import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/rider_home/domain/services/day_period.dart';

void main() {
  const table = {
    4: DayPeriod.evening,
    5: DayPeriod.morning,
    11: DayPeriod.morning,
    12: DayPeriod.afternoon,
    16: DayPeriod.afternoon,
    17: DayPeriod.evening,
    23: DayPeriod.evening,
  };
  table.forEach((hour, period) {
    test('hour $hour is $period', () {
      expect(DayPeriod.of(DateTime(2026, 11, 3, hour)), period);
    });
  });
}
