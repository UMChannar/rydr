import 'package:rydr/core/utils/local_days.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/earnings/domain/entities/daily_earnings.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';

/// Adds up a driver's earnings, trips and online time over local calendar days.
///
/// A trip earns the driver's share of its fare (after the commission) plus the
/// tip, which carries no commission. Only completed trips count, by the moment
/// they completed; cancelled trips earn nothing.
class EarningsCalculator {
  const EarningsCalculator(this._payout);

  /// The days in the "Last 7 days" period.
  static const weekDays = 7;

  final DriverPayoutCalculator _payout;

  /// The local span of [period], from the start of its first day to the start
  /// of the day after today ([end] is exclusive).
  ({DateTime start, DateTime end}) windowFor(
    EarningsPeriod period, {
    required DateTime nowLocal,
  }) => LocalDays.window(switch (period) {
    EarningsPeriod.today => 1,
    EarningsPeriod.last7Days => weekDays,
  }, nowLocal: nowLocal);

  EarningsSummary summarize({
    required List<Ride> trips,
    required List<OnlineSession> sessions,
    required EarningsPeriod period,
    required DateTime now,
  }) {
    final window = windowFor(period, nowLocal: now.toLocal());
    final counted = _completedIn(trips, window.start, window.end);
    final fares = counted.fold<int>(0, (sum, t) => sum + t.fare.total);
    return EarningsSummary(
      earnings: counted.fold<int>(0, (sum, t) => sum + _earningsOf(t)),
      trips: counted.length,
      online: _onlineWithin(sessions, window.start, window.end, now),
      // Mean rounded half up.
      averageFare: counted.isEmpty
          ? null
          : (2 * fares + counted.length) ~/ (2 * counted.length),
    );
  }

  /// One entry for each of the last 7 local days, oldest first, today last.
  List<DailyEarnings> daily({
    required List<Ride> trips,
    required DateTime now,
  }) {
    return [
      for (final day in LocalDays.lastDays(weekDays, nowLocal: now.toLocal()))
        DailyEarnings(
          day: day,
          earnings: _completedIn(
            trips,
            day,
            DateTime(day.year, day.month, day.day + 1),
          ).fold<int>(0, (sum, t) => sum + _earningsOf(t)),
        ),
    ];
  }

  /// The mean stars of the rated trips; null when none is rated.
  double? averageRating(List<Ride> trips) {
    final stars = [
      for (final trip in trips)
        if (trip.driverReview case final review?) review.stars,
    ];
    if (stars.isEmpty) return null;
    return stars.fold<int>(0, (sum, s) => sum + s) / stars.length;
  }

  int _earningsOf(Ride trip) =>
      _payout.split(trip.fare.total).earnings + trip.tip;

  List<Ride> _completedIn(List<Ride> trips, DateTime start, DateTime end) {
    bool inside(DateTime? at) =>
        at != null && !at.isBefore(start) && at.isBefore(end);
    return [
      for (final trip in trips)
        if (trip.status == RideStatus.completed && inside(trip.completedAt))
          trip,
    ];
  }

  /// Session time inside [start, end), counting an open session up to [now].
  Duration _onlineWithin(
    List<OnlineSession> sessions,
    DateTime start,
    DateTime end,
    DateTime now,
  ) {
    var total = Duration.zero;
    for (final session in sessions) {
      final from = session.start.isBefore(start) ? start : session.start;
      var to = session.end ?? now;
      if (to.isAfter(now)) to = now;
      if (to.isAfter(end)) to = end;
      if (to.isAfter(from)) total += to.difference(from);
    }
    return total;
  }
}
