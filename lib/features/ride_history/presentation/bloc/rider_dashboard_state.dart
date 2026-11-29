import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride_history/domain/entities/rider_spend_summary.dart';

/// [empty] means the rider has no completed trip in the last 30 days.
enum RiderDashboardStatus { initial, loading, success, empty, failure }

final class RiderDashboardState extends Equatable {
  const RiderDashboardState({
    this.status = RiderDashboardStatus.initial,
    this.summary,
    this.failure,
  });

  final RiderDashboardStatus status;
  final RiderSpendSummary? summary;
  final Failure? failure;

  /// Omitting [summary] keeps it; omitting [failure] clears it.
  RiderDashboardState copyWith({
    RiderDashboardStatus? status,
    RiderSpendSummary? summary,
    Failure? failure,
  }) => RiderDashboardState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, summary, failure];
}
