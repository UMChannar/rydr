import 'package:rydr/features/booking/domain/entities/distance_unit.dart';
import 'package:rydr/features/booking/domain/entities/formatted_distance.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension FormattedDistanceL10n on FormattedDistance {
  String label(AppLocalizations l10n) => switch (unit) {
    DistanceUnit.meters => l10n.distanceMeters(amount),
    DistanceUnit.kilometers => l10n.distanceKilometers(amount),
  };
}
