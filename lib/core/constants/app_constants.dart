import 'package:rydr/core/services/coordinates.dart';

abstract final class AppConstants {
  /// Islamabad, Blue Area. Where the map opens before (or without) a GPS fix.
  static const Coordinates defaultMapCenter = Coordinates(33.6938, 73.0652);

  static const double mapInitialZoom = 15;
  static const double mapMinZoom = 4;
  static const double mapMaxZoom = 19;
  static const String mapUserAgentPackageName = 'com.umchannar.rydr';

  /// Pakistan police emergency line, dialled by the SOS button.
  static const String emergencyNumber = '15';
}
