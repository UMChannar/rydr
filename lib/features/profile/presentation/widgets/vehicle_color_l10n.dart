import 'dart:ui';

import 'package:rydr/core/theme/app_palette.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension VehicleColorL10n on VehicleColor {
  String label(AppLocalizations l10n) => switch (this) {
    VehicleColor.white => l10n.vehicleColorWhite,
    VehicleColor.black => l10n.vehicleColorBlack,
    VehicleColor.silver => l10n.vehicleColorSilver,
    VehicleColor.grey => l10n.vehicleColorGrey,
    VehicleColor.red => l10n.vehicleColorRed,
    VehicleColor.blue => l10n.vehicleColorBlue,
  };

  Color get swatch => switch (this) {
    VehicleColor.white => AppPalette.vehicleWhite,
    VehicleColor.black => AppPalette.vehicleBlack,
    VehicleColor.silver => AppPalette.vehicleSilver,
    VehicleColor.grey => AppPalette.vehicleGrey,
    VehicleColor.red => AppPalette.vehicleRed,
    VehicleColor.blue => AppPalette.vehicleBlue,
  };
}
