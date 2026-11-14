import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension RideShareMessage on AppLocalizations {
  /// The text a rider shares so someone else can follow the trip. Without the
  /// driver's card it names only the trip's two ends.
  String rideShareText({
    required String pickupName,
    required String dropoffName,
    DriverPublicProfile? driver,
  }) {
    if (driver == null) {
      return rideShareMessageNoDriver(pickupName, dropoffName);
    }
    return rideShareMessage(
      driver.name,
      '${driver.vehicle.make} ${driver.vehicle.model}',
      driver.vehicle.plate,
      pickupName,
      dropoffName,
    );
  }
}
