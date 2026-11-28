import 'package:rydr/core/utils/local_days.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';

/// Filters a driver's trips and groups them by local day.
abstract final class DriverTripsFilter {
  /// The trips that match [filter]. Cancelled means cancelled by either side;
  /// `noDriverFound` never matches a filter other than [TripFilter.all].
  static List<Ride> apply(List<Ride> trips, TripFilter filter) => [
    for (final trip in trips)
      if (switch (filter) {
        TripFilter.all => true,
        TripFilter.completed => trip.status == RideStatus.completed,
        TripFilter.cancelled =>
          trip.status == RideStatus.cancelledByRider ||
              trip.status == RideStatus.cancelledByDriver,
      })
        trip,
  ];

  /// The moment a trip belongs to a day: when it completed, else when it was
  /// requested (cancelled trips have no completion time). UTC.
  static DateTime whenOf(Ride trip) => trip.completedAt ?? trip.requestedAt;

  /// [trips] grouped by the local day of [whenOf], newest day first and each
  /// day's trips newest first.
  static List<({DateTime day, List<Ride> rides})> byDay(List<Ride> trips) {
    final sorted = [...trips]..sort((a, b) => whenOf(b).compareTo(whenOf(a)));
    final days = <({DateTime day, List<Ride> rides})>[];
    for (final trip in sorted) {
      final day = LocalDays.startOf(whenOf(trip).toLocal());
      if (days.isNotEmpty && days.last.day == day) {
        days.last.rides.add(trip);
      } else {
        days.add((day: day, rides: [trip]));
      }
    }
    return days;
  }
}
