import 'package:rydr/features/profile/domain/entities/vehicle.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';

class VehicleModel {
  const VehicleModel({
    required this.make,
    required this.model,
    required this.color,
    required this.plate,
  });

  factory VehicleModel.fromEntity(Vehicle vehicle) => VehicleModel(
    make: vehicle.make,
    model: vehicle.model,
    color: vehicle.color,
    plate: vehicle.plate,
  );

  /// Null when any field is missing, of the wrong type or an unknown colour.
  /// Never throws, so a damaged record cannot break reading the profile.
  static VehicleModel? tryFromMap(Object? raw) {
    if (raw is! Map) return null;
    final make = raw['make'];
    final model = raw['model'];
    final plate = raw['plate'];
    final color = raw['color'];
    if (make is! String || model is! String || plate is! String) return null;
    if (color is! String) return null;
    final parsedColor = VehicleColor.values.asNameMap()[color];
    if (parsedColor == null) return null;
    return VehicleModel(
      make: make,
      model: model,
      color: parsedColor,
      plate: plate,
    );
  }

  final String make;
  final String model;
  final VehicleColor color;
  final String plate;

  Vehicle toEntity() =>
      Vehicle(make: make, model: model, color: color, plate: plate);

  Map<String, dynamic> toMap() => {
    'make': make,
    'model': model,
    'color': color.name,
    'plate': plate,
  };
}
