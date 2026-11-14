import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';

abstract final class TripClock {
  /// Free waiting time left after the driver arrived at [arrivedAt], between
  /// zero and the full allowance (a clock that runs behind the backend's must
  /// not show more than that).
  static Duration freeWaitingLeft({
    required DateTime arrivedAt,
    required DateTime now,
  }) {
    final left = _nonNegative(
      RideTimeouts.freeWaiting - now.difference(arrivedAt),
    );
    return left > RideTimeouts.freeWaiting ? RideTimeouts.freeWaiting : left;
  }

  /// Time since [since]; never negative.
  static Duration elapsed({required DateTime since, required DateTime now}) =>
      _nonNegative(now.difference(since));

  static Duration _nonNegative(Duration duration) =>
      duration.isNegative ? Duration.zero : duration;
}
