import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/earnings/domain/entities/daily_earnings.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// [empty] means no completed trip in the last 7 days.
enum EarningsStatus { initial, loading, success, empty, failure }

final class EarningsState extends Equatable {
  const EarningsState({
    this.status = EarningsStatus.initial,
    this.period = EarningsPeriod.today,
    this.today = EarningsSummary.zero,
    this.week = EarningsSummary.zero,
    this.daily = const [],
    this.rating,
    this.recentTrips = const [],
    this.failure,
  });

  final EarningsStatus status;
  final EarningsPeriod period;
  final EarningsSummary today;
  final EarningsSummary week;

  /// The last 7 local days, oldest first.
  final List<DailyEarnings> daily;

  /// The mean rating of the driver's trips; null when none is rated.
  final double? rating;

  /// The two newest completed trips.
  final List<Ride> recentTrips;
  final Failure? failure;

  /// Whether [today] and [week] hold real numbers.
  bool get hasData =>
      status == EarningsStatus.success || status == EarningsStatus.empty;

  /// The summary of the selected [period].
  EarningsSummary get selected => period == EarningsPeriod.today ? today : week;

  /// Omitting [failure] clears it.
  EarningsState copyWith({
    EarningsStatus? status,
    EarningsPeriod? period,
    EarningsSummary? today,
    EarningsSummary? week,
    List<DailyEarnings>? daily,
    double? rating,
    bool clearRating = false,
    List<Ride>? recentTrips,
    Failure? failure,
  }) => EarningsState(
    status: status ?? this.status,
    period: period ?? this.period,
    today: today ?? this.today,
    week: week ?? this.week,
    daily: daily ?? this.daily,
    rating: clearRating ? null : (rating ?? this.rating),
    recentTrips: recentTrips ?? this.recentTrips,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    today,
    week,
    daily,
    rating,
    recentTrips,
    failure,
  ];
}
