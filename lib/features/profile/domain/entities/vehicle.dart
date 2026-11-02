import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';

class Vehicle extends Equatable {
  const Vehicle({
    required this.make,
    required this.model,
    required this.color,
    required this.plate,
  });

  final String make;
  final String model;
  final VehicleColor color;
  final String plate;

  Vehicle copyWith({
    String? make,
    String? model,
    VehicleColor? color,
    String? plate,
  }) => Vehicle(
    make: make ?? this.make,
    model: model ?? this.model,
    color: color ?? this.color,
    plate: plate ?? this.plate,
  );

  @override
  List<Object?> get props => [make, model, color, plate];
}
