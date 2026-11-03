import 'package:rydr/core/services/location_access.dart';

/// Whether the app can read the device location right now.
enum LocationAvailability {
  granted,
  denied,
  deniedForever,
  serviceDisabled;

  /// A switched-off device location service wins over the permission.
  static LocationAvailability from({
    required bool serviceEnabled,
    required LocationAccess access,
  }) {
    if (!serviceEnabled) return serviceDisabled;
    return switch (access) {
      LocationAccess.granted => granted,
      LocationAccess.denied => denied,
      LocationAccess.deniedForever => deniedForever,
    };
  }
}
