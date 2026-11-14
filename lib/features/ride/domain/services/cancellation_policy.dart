import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// Fees are shown to the rider only; no payment is collected.
abstract final class CancellationPolicy {
  /// Paisa (Rs 100).
  static const lateCancelFee = 10000;

  static int feeFor(RideStatus status) =>
      status == RideStatus.driverArrived ? lateCancelFee : 0;
}
