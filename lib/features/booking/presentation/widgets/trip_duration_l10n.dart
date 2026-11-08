import 'dart:math' as math;

import 'package:rydr/l10n/app_localizations.dart';

extension TripDurationL10n on AppLocalizations {
  /// "18 min", or "1 h 5 min" from an hour on. Rounds to the nearest minute
  /// and shows at least one.
  String tripDuration(int seconds) {
    final minutes = math.max(1, (seconds / 60).round());
    if (minutes < 60) return tripDurationMinutes(minutes);
    return tripDurationHoursMinutes(minutes ~/ 60, minutes % 60);
  }
}
