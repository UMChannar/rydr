import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';
import 'package:rydr/features/ride_history/domain/services/driver_trips_filter.dart';
import 'package:rydr/features/ride_history/domain/services/trip_date_kind.dart';

/// [empty] means the selected filter matches no trip.
enum DriverTripsStatus { initial, loading, success, empty, failure }

/// One local day of trips.
typedef DriverTripsDay = ({
  DateTime day,
  TripDateKind kind,
  List<Ride> rides,
});

final class DriverTripsState extends Equatable {
  const DriverTripsState({
    this.status = DriverTripsStatus.initial,
    this.filter = TripFilter.all,
    this.all = const [],
    this.nowLocal,
    this.failure,
  });

  final DriverTripsStatus status;
  final TripFilter filter;

  /// Every trip of the driver, before the filter.
  final List<Ride> all;

  /// When [all] was last received, in local time; the days are named from it.
  final DateTime? nowLocal;
  final Failure? failure;

  /// The trips that match [filter], by local day, newest first.
  List<DriverTripsDay> get days {
    final now = nowLocal;
    if (now == null) return const [];
    return [
      for (final group in DriverTripsFilter.byDay(
        DriverTripsFilter.apply(all, filter),
      ))
        (
          day: group.day,
          kind: kindOf(group.day, nowLocal: now),
          rides: group.rides,
        ),
    ];
  }

  /// Omitting [failure] clears it.
  DriverTripsState copyWith({
    DriverTripsStatus? status,
    TripFilter? filter,
    List<Ride>? all,
    DateTime? nowLocal,
    Failure? failure,
  }) => DriverTripsState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    all: all ?? this.all,
    nowLocal: nowLocal ?? this.nowLocal,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, filter, all, nowLocal, failure];
}
