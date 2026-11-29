import 'package:rydr/l10n/app_localizations.dart';

extension OnlineDurationL10n on AppLocalizations {
  /// "4h 12m", or "35m" under an hour. Seconds are dropped.
  String onlineDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    return hours > 0
        ? onlineDurationHoursMinutes(hours, totalMinutes % 60)
        : onlineDurationMinutes(totalMinutes);
  }
}
