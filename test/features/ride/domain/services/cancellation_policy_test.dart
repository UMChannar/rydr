import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/cancellation_policy.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';

void main() {
  for (final status in RideStatus.values) {
    test('fee for ${status.name}', () {
      expect(
        CancellationPolicy.feeFor(status),
        status == RideStatus.driverArrived ? 10000 : 0,
      );
    });
  }
  test('driver search expires after sixty seconds', () {
    expect(RideTimeouts.driverSearch, const Duration(seconds: 60));
  });
}
