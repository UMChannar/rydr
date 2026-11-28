import 'package:equatable/equatable.dart';

/// What a driver earned over a period. Amounts are in paisa.
final class EarningsSummary extends Equatable {
  const EarningsSummary({
    required this.earnings,
    required this.trips,
    required this.online,
    required this.averageFare,
  });

  static const zero = EarningsSummary(
    earnings: 0,
    trips: 0,
    online: Duration.zero,
    averageFare: null,
  );

  /// What the driver keeps from completed trips: fares after the commission,
  /// plus tips.
  final int earnings;

  /// Completed trips.
  final int trips;

  /// Time spent online.
  final Duration online;

  /// The mean fare of the completed trips; null without any.
  final int? averageFare;

  @override
  List<Object?> get props => [earnings, trips, online, averageFare];
}
