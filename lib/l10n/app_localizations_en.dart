// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rydr';

  @override
  String get startupErrorTitle => 'Couldn\'t start Rydr';

  @override
  String get startupErrorMessage =>
      'Something went wrong while starting the app. Please try again.';

  @override
  String get startupErrorRetry => 'Try again';

  @override
  String get themePreviewTitle => 'Theme preview';

  @override
  String get themePreviewFare => 'Rs 520';

  @override
  String get themePreviewHeadline => 'Where to?';

  @override
  String get themePreviewTitleSample => 'Driver is arriving';

  @override
  String get themePreviewBody => 'White Corolla · LEB 4821';

  @override
  String get themePreviewLabel => 'PICKUP';

  @override
  String get themePreviewPrimary => 'Confirm Economy';

  @override
  String get themePreviewStrong => 'Request again';

  @override
  String get themePreviewOutline => 'Share live trip';

  @override
  String get themePreviewLink => 'Terms';

  @override
  String get themePreviewInputLabel => 'MOBILE NUMBER';

  @override
  String get themePreviewInputHint => '300 123 4567';

  @override
  String get themePreviewInputError => 'Enter a valid number';

  @override
  String get themePreviewChip => 'Clean car';

  @override
  String get themePreviewSwitch => 'Notifications';

  @override
  String get themePreviewShowSnackbar => 'Show snackbar';

  @override
  String get themePreviewSnackbarMessage => 'Ride booked';

  @override
  String get themePreviewShowSheet => 'Open sheet';

  @override
  String get appWordmark => 'rydr';

  @override
  String get buttonLoadingSemantics => 'Loading';
}
