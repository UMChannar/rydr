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

  @override
  String get phoneEntryTitle => 'What\'s your phone number?';

  @override
  String get phoneEntrySubtitle =>
      'We\'ll text you a code to sign in or create your account.';

  @override
  String get phoneEntryLabel => 'MOBILE NUMBER';

  @override
  String get phoneEntrySmsNotice => 'Standard SMS rates may apply.';

  @override
  String get phoneEntrySendCode => 'Send code';

  @override
  String phoneEntryTerms(String terms, String privacy) {
    return 'By continuing you agree to our $terms and $privacy.';
  }

  @override
  String get termsLabel => 'Terms';

  @override
  String get privacyLabel => 'Privacy Policy';

  @override
  String countryCodeButtonSemantics(String country, String dialCode) {
    return 'Country code: $country $dialCode';
  }

  @override
  String get countryPickerTitle => 'Select country';

  @override
  String countryName(String isoCode) {
    String _temp0 = intl.Intl.selectLogic(
      isoCode,
      {
        'PK': 'Pakistan',
        'IN': 'India',
        'AE': 'United Arab Emirates',
        'SA': 'Saudi Arabia',
        'GB': 'United Kingdom',
        'US': 'United States',
        'other': '$isoCode',
      },
    );
    return '$_temp0';
  }

  @override
  String get phoneErrorEmpty => 'Enter your phone number.';

  @override
  String get phoneErrorInvalidCharacters => 'Use digits only.';

  @override
  String get phoneErrorTooShort => 'That number is too short.';

  @override
  String get phoneErrorTooLong => 'That number is too long.';

  @override
  String get otpTitle => 'Enter the code';

  @override
  String otpSubtitle(int length, String phoneNumber) {
    return 'We texted a $length-digit code to $phoneNumber.';
  }

  @override
  String get otpEditNumber => 'Edit';

  @override
  String otpCodeSemantics(int count, int length) {
    return 'Verification code, $count of $length digits entered';
  }

  @override
  String otpResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get otpResend => 'Resend code';

  @override
  String get otpPrivacyNote =>
      'Your number is only shared with your driver during an active trip.';

  @override
  String get otpVerify => 'Verify';

  @override
  String otpDemoHint(String code) {
    return 'Demo mode: use code $code';
  }

  @override
  String get backTooltip => 'Back';

  @override
  String get homePlaceholderTitle => 'Home';

  @override
  String homePlaceholderSignedInAs(String phoneNumber) {
    return 'Signed in as $phoneNumber';
  }

  @override
  String get homePlaceholderSignOut => 'Sign out';

  @override
  String get homePlaceholderThemePreview => 'Theme preview';
}
