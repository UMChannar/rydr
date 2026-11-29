import 'package:equatable/equatable.dart';

/// What a driver earned on one local day, in paisa.
final class DailyEarnings extends Equatable {
  const DailyEarnings({required this.day, required this.earnings});

  /// Midnight at the start of the day, local time.
  final DateTime day;
  final int earnings;

  @override
  List<Object?> get props => [day, earnings];
}
