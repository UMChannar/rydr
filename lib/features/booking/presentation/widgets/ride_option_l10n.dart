import 'package:flutter/material.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/l10n/app_localizations.dart';

/// How the rider sees a ride type on the options list.
extension RideOptionL10n on RideType {
  String seats(AppLocalizations l10n) => l10n.rideOptionSeats(switch (this) {
    RideType.bike => 1,
    RideType.economy || RideType.comfort => 4,
  });

  /// A short note, or null when the ride type has none.
  String? tagline(AppLocalizations l10n) => switch (this) {
    RideType.bike => l10n.rideOptionBikeTagline,
    RideType.economy => null,
    RideType.comfort => l10n.rideOptionComfortTagline,
  };

  IconData get icon => switch (this) {
    RideType.bike => Icons.two_wheeler,
    RideType.economy => Icons.directions_car,
    RideType.comfort => Icons.airline_seat_recline_extra,
  };
}
