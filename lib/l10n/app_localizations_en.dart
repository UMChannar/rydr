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
  String get startupErrorSignOut => 'Sign out';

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

  @override
  String get splashTagline => 'Your city, on demand.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingSlideSemantics(int current, int total) {
    return 'Slide $current of $total';
  }

  @override
  String get onboardingBookTitle => 'Book a ride in three taps.';

  @override
  String get onboardingBookBody =>
      'Pick where you\'re going, compare bike, economy and comfort, and see the fare before you confirm.';

  @override
  String get onboardingTrackTitle => 'Track every turn, live.';

  @override
  String get onboardingTrackBody =>
      'Watch your driver come to you in real time, then share the trip with anyone in one tap.';

  @override
  String get onboardingPayTitle => 'Pay your way. No surprises.';

  @override
  String get onboardingPayBody =>
      'Cash or card, with a clear fare breakdown and a receipt for every trip.';

  @override
  String get onboardingPreviewDestination => 'Centaurus Mall';

  @override
  String get rideTypeBike => 'Bike';

  @override
  String get rideTypeEconomy => 'Economy';

  @override
  String get rideTypeComfort => 'Comfort';

  @override
  String get onboardingPreviewEconomyEta => '4 min away';

  @override
  String get onboardingPreviewFareBike => 'Rs 240';

  @override
  String get onboardingPreviewFareEconomy => 'Rs 520';

  @override
  String get onboardingPreviewFareComfort => 'Rs 780';

  @override
  String get onboardingPreviewDriverInitials => 'IK';

  @override
  String get onboardingPreviewDriverArriving => 'Imran is 3 min away';

  @override
  String get onboardingPreviewVehicle => 'White Corolla · LEB 4821';

  @override
  String get onboardingPreviewEtaChip => '3 min';

  @override
  String get onboardingPreviewTripFare => 'Trip fare';

  @override
  String get onboardingPreviewPromoApplied => 'Promo applied';

  @override
  String get onboardingPreviewBaseDistance => 'Base + distance';

  @override
  String get onboardingPreviewBaseDistanceAmount => 'Rs 388';

  @override
  String get onboardingPreviewTime => 'Time · 18 min';

  @override
  String get onboardingPreviewTimeAmount => 'Rs 126';

  @override
  String get onboardingPreviewPromoCode => 'RYDR50';

  @override
  String get onboardingPreviewPromoAmount => '−Rs 50';

  @override
  String get onboardingPreviewTotal => 'Total';

  @override
  String get onboardingPreviewTotalAmount => 'Rs 464';

  @override
  String get paymentMethodCash => 'Cash';

  @override
  String get paymentMethodCard => 'Card';

  @override
  String get roleSelectTitle => 'How will you use Rydr?';

  @override
  String get roleSelectSubtitle => 'You can\'t switch later from this account.';

  @override
  String get roleRiderTitle => 'I need rides';

  @override
  String get roleRiderBody =>
      'Book a bike, economy or comfort ride and track it live.';

  @override
  String get roleDriverTitle => 'I want to drive';

  @override
  String get roleDriverBody =>
      'Go online when you like, accept nearby trips and track earnings.';

  @override
  String get roleContinueAsRider => 'Continue as rider';

  @override
  String get roleContinueAsDriver => 'Continue as driver';

  @override
  String roleSelectStepSemantics(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get homeSignedInAsRider => 'Signed in as a rider';

  @override
  String get homeSignedInAsDriver => 'Signed in as a driver';
}
