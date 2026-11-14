import 'package:rydr/features/ride/domain/entities/driver_payout.dart';

/// Splits a fare into Rydr's commission and the driver's earnings. The
/// commission is a demo figure for display only.
class DriverPayoutCalculator {
  const DriverPayoutCalculator();

  static const int commissionPercent = 15;

  /// The commission is [commissionPercent] of [fare], rounded half up to the
  /// nearest 100 paisa (a whole rupee). All amounts are in paisa.
  DriverPayout split(int fare) {
    final commission = (fare * commissionPercent + 5000) ~/ 10000 * 100;
    return DriverPayout(
      fare: fare,
      commission: commission,
      earnings: fare - commission,
    );
  }
}
