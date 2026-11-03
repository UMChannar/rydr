import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension PlaceTargetL10n on PlaceTarget {
  /// Hint of the search field for this target.
  String searchHint(AppLocalizations l10n) => switch (this) {
    PlaceTarget.pickup => l10n.placeSearchPickupHint,
    PlaceTarget.dropoff => l10n.placeSearchDropoffHint,
    PlaceTarget.home => l10n.placeSearchHomeHint,
    PlaceTarget.work => l10n.placeSearchWorkHint,
  };

  /// Small caption above the address on the map pick screen.
  String pickLabel(AppLocalizations l10n) => switch (this) {
    PlaceTarget.pickup => l10n.pickOnMapLabelPickup,
    PlaceTarget.dropoff => l10n.pickOnMapLabelDropoff,
    PlaceTarget.home => l10n.savedPlaceHome,
    PlaceTarget.work => l10n.savedPlaceWork,
  };

  String confirmLabel(AppLocalizations l10n) => switch (this) {
    PlaceTarget.pickup => l10n.pickOnMapConfirmPickup,
    PlaceTarget.dropoff => l10n.pickOnMapConfirmDropoff,
    PlaceTarget.home => l10n.pickOnMapSetHome,
    PlaceTarget.work => l10n.pickOnMapSetWork,
  };
}
