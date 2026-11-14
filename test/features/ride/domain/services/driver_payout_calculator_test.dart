import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';

void main() {
  const calculator = DriverPayoutCalculator();

  // fare, commission, earnings, all in paisa.
  const table = [
    (52000, 7800, 44200),
    (78000, 11700, 66300),
    (24000, 3600, 20400),
    (10000, 1500, 8500),
    (1000, 200, 800),
    (0, 0, 0),
  ];

  for (final (fare, commission, earnings) in table) {
    test('$fare paisa -> $commission commission, $earnings earnings', () {
      expect(
        calculator.split(fare),
        DriverPayout(fare: fare, commission: commission, earnings: earnings),
      );
    });
  }

  test('rounds half up to the nearest rupee and never loses a paisa', () {
    // 15% of 1030 is 154.5, which rounds to 200; of 700 is 105, which is 100.
    expect(calculator.split(1030).commission, 200);
    expect(calculator.split(700).commission, 100);
    for (var fare = 0; fare <= 5000; fare += 7) {
      final payout = calculator.split(fare);
      expect(payout.commission + payout.earnings, fare);
      expect(payout.commission % 100, 0);
    }
  });

  test('the commission rate is 15 percent', () {
    expect(DriverPayoutCalculator.commissionPercent, 15);
  });
}
