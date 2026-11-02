import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension RideTypeL10n on RideType {
  String label(AppLocalizations l10n) => switch (this) {
    RideType.bike => l10n.rideTypeBike,
    RideType.economy => l10n.rideTypeEconomy,
    RideType.comfort => l10n.rideTypeComfort,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    RideType.bike => l10n.rideTypeBikeHint,
    RideType.economy => l10n.rideTypeEconomyHint,
    RideType.comfort => l10n.rideTypeComfortHint,
  };
}
