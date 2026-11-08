import 'package:rydr/l10n/app_localizations.dart';

extension MoneyL10n on AppLocalizations {
  /// "Rs 1,250" for an amount in minor units (paisa), rounded half up to whole
  /// rupees.
  String money(int minorUnits) => fareAmount((minorUnits + 50) ~/ 100);
}
