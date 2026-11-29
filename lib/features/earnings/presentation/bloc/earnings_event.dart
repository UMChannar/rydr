import 'package:equatable/equatable.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';

sealed class EarningsEvent extends Equatable {
  const EarningsEvent();

  @override
  List<Object?> get props => [];
}

/// Start following the driver's trips and online time.
final class EarningsSubscriptionRequested extends EarningsEvent {
  const EarningsSubscriptionRequested(this.driverId);

  final String driverId;

  @override
  List<Object?> get props => [driverId];
}

/// Fetch again, for example after a trip ends.
final class EarningsRefreshRequested extends EarningsEvent {
  const EarningsRefreshRequested();
}

final class EarningsPeriodSelected extends EarningsEvent {
  const EarningsPeriodSelected(this.period);

  final EarningsPeriod period;

  @override
  List<Object?> get props => [period];
}
