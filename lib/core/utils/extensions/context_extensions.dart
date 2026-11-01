import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
