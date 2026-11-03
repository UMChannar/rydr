import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';

void main() {
  const table = {
    4: GreetingPeriod.evening,
    5: GreetingPeriod.morning,
    11: GreetingPeriod.morning,
    12: GreetingPeriod.afternoon,
    16: GreetingPeriod.afternoon,
    17: GreetingPeriod.evening,
    23: GreetingPeriod.evening,
  };
  table.forEach((hour, period) {
    test('hour $hour is $period', () {
      expect(GreetingPeriod.of(DateTime(2026, 11, 3, hour)), period);
    });
  });
}
