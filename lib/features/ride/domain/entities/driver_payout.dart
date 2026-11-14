import 'package:equatable/equatable.dart';

/// How a fare splits between Rydr and the driver, in paisa.
final class DriverPayout extends Equatable {
  const DriverPayout({
    required this.fare,
    required this.commission,
    required this.earnings,
  });

  final int fare;
  final int commission;
  final int earnings;

  @override
  List<Object?> get props => [fare, commission, earnings];
}
