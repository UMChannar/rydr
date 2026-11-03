import 'package:equatable/equatable.dart';

/// A point on Earth in degrees. Pure Dart so the domain never imports a map
/// or location plugin.
final class Coordinates extends Equatable {
  const Coordinates(this.latitude, this.longitude)
    : assert(latitude >= -90 && latitude <= 90, 'latitude out of range'),
      assert(longitude >= -180 && longitude <= 180, 'longitude out of range');

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];

  /// Omits the values on purpose: a location is personal data and must not
  /// reach logs or error messages.
  @override
  String toString() => 'Coordinates(redacted)';
}
