import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

/// A named spot a rider can be picked up from or dropped at. [id] is stable
/// per source (`osm:...`, `seed:...`, `geo:...`) so a place chosen twice is
/// the same place.
final class Place extends Equatable {
  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.coordinates,
  });

  /// Id of a place known only by where it is (a dropped pin).
  static String geoId(Coordinates at) =>
      'geo:${at.latitude.toStringAsFixed(5)},${at.longitude.toStringAsFixed(5)}';

  final String id;
  final String name;
  final String address;
  final Coordinates coordinates;

  @override
  List<Object?> get props => [id, name, address, coordinates];

  /// Omits the values on purpose: a place is personal data and must not reach
  /// logs or error messages.
  @override
  String toString() => 'Place(redacted)';
}
