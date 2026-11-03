import 'package:latlong2/latlong.dart';
import 'package:rydr/core/services/coordinates.dart';

/// Presentation-only bridge to the map plugin's point type.
extension CoordinatesLatLng on Coordinates {
  LatLng toLatLng() => LatLng(latitude, longitude);
}
