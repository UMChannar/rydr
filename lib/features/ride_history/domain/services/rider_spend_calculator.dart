import 'package:rydr/core/utils/local_days.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/entities/daily_spend.dart';
import 'package:rydr/features/ride_history/domain/entities/ride_type_usage.dart';
import 'package:rydr/features/ride_history/domain/entities/rider_spend_summary.dart';
import 'package:rydr/features/ride_history/domain/entities/top_destination.dart';

/// Turns a rider's rides into the dashboard figures. Only completed rides
/// count: a cancellation fee is display-only and never charged.
class RiderSpendCalculator {
  const RiderSpendCalculator();

  static const summaryDays = 30;
  static const chartDays = 7;
  static const maxDestinations = 3;

  /// [now] is UTC (from the clock); the days are local calendar days.
  RiderSpendSummary summarize(List<Ride> rides, {required DateTime now}) {
    final nowLocal = now.toLocal();
    final window = LocalDays.window(summaryDays, nowLocal: nowLocal);
    final days = LocalDays.lastDays(chartDays, nowLocal: nowLocal);
    final spentPerDay = List.filled(chartDays, 0);
    final counted = <({Ride ride, DateTime at})>[];
    var spent = 0;
    for (final ride in rides) {
      final completedAt = ride.completedAt?.toLocal();
      if (ride.status != RideStatus.completed || completedAt == null) continue;
      if (completedAt.isBefore(window.start) ||
          !completedAt.isBefore(window.end)) {
        continue;
      }
      counted.add((ride: ride, at: completedAt));
      spent += ride.totalPaid;
      final index = days.lastIndexWhere((day) => !completedAt.isBefore(day));
      if (index >= 0 && !completedAt.isBefore(days.first)) {
        spentPerDay[index] += ride.totalPaid;
      }
    }
    return RiderSpendSummary(
      spent: spent,
      trips: counted.length,
      daily: [
        for (var i = 0; i < chartDays; i++)
          DailySpend(day: days[i], amount: spentPerDay[i]),
      ],
      topRideType: _topRideType(counted),
      topDestinations: _topDestinations(counted),
    );
  }

  RideTypeUsage? _topRideType(List<({Ride ride, DateTime at})> counted) {
    final trips = <RideType, int>{};
    final latest = <RideType, DateTime>{};
    for (final (:ride, :at) in counted) {
      trips.update(ride.rideType, (n) => n + 1, ifAbsent: () => 1);
      final seen = latest[ride.rideType];
      if (seen == null || at.isAfter(seen)) latest[ride.rideType] = at;
    }
    RideType? best;
    for (final type in RideType.values) {
      final count = trips[type];
      if (count == null) continue;
      if (best == null ||
          count > trips[best]! ||
          (count == trips[best] && latest[type]!.isAfter(latest[best]!))) {
        best = type;
      }
    }
    return best == null
        ? null
        : RideTypeUsage(rideType: best, trips: trips[best]!);
  }

  List<TopDestination> _topDestinations(
    List<({Ride ride, DateTime at})> counted,
  ) {
    final groups = <String, ({Place place, DateTime at, int trips})>{};
    for (final (:ride, :at) in counted) {
      final place = ride.dropoff;
      final key =
          '${place.name.trim().toLowerCase()}|'
          '${place.address.trim().toLowerCase()}';
      final group = groups[key];
      if (group == null) {
        groups[key] = (place: place, at: at, trips: 1);
      } else if (at.isAfter(group.at)) {
        groups[key] = (place: place, at: at, trips: group.trips + 1);
      } else {
        groups[key] = (
          place: group.place,
          at: group.at,
          trips: group.trips + 1,
        );
      }
    }
    final sorted = groups.values.toList()
      ..sort((a, b) {
        final byTrips = b.trips.compareTo(a.trips);
        return byTrips != 0 ? byTrips : b.at.compareTo(a.at);
      });
    return [
      for (final group in sorted.take(maxDestinations))
        TopDestination(place: group.place, trips: group.trips),
    ];
  }
}
