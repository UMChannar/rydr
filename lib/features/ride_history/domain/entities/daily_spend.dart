import 'package:equatable/equatable.dart';

/// What a rider paid on one local day, in minor units.
final class DailySpend extends Equatable {
  const DailySpend({required this.day, required this.amount});

  /// Local midnight of the day.
  final DateTime day;
  final int amount;

  @override
  List<Object?> get props => [day, amount];
}
