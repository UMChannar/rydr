import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// App name shown in the task switcher.
  ///
  /// In en, this message translates to:
  /// **'Rydr'**
  String get appTitle;

  /// Title of the fallback screen shown when app startup fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start Rydr'**
  String get startupErrorTitle;

  /// Message of the fallback screen shown when app startup fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while starting the app. Please try again.'**
  String get startupErrorMessage;

  /// Retry button label on the startup failure screen.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get startupErrorRetry;

  /// Secondary button on the startup failure screen that signs the user out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get startupErrorSignOut;

  /// Title of the temporary theme preview page.
  ///
  /// In en, this message translates to:
  /// **'Theme preview'**
  String get themePreviewTitle;

  /// Sample fare amount for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Rs 520'**
  String get themePreviewFare;

  /// Sample headline text for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get themePreviewHeadline;

  /// Sample title text for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Driver is arriving'**
  String get themePreviewTitleSample;

  /// Sample body text for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'White Corolla · LEB 4821'**
  String get themePreviewBody;

  /// Sample label text for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'PICKUP'**
  String get themePreviewLabel;

  /// Sample primary button label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Confirm Economy'**
  String get themePreviewPrimary;

  /// Sample strong button label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Request again'**
  String get themePreviewStrong;

  /// Sample outlined button label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Share live trip'**
  String get themePreviewOutline;

  /// Sample text button label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get themePreviewLink;

  /// Sample input label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'MOBILE NUMBER'**
  String get themePreviewInputLabel;

  /// Sample input hint for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'300 123 4567'**
  String get themePreviewInputHint;

  /// Sample input error for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get themePreviewInputError;

  /// Sample chip label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Clean car'**
  String get themePreviewChip;

  /// Sample switch label for the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get themePreviewSwitch;

  /// Button label that shows a sample snackbar.
  ///
  /// In en, this message translates to:
  /// **'Show snackbar'**
  String get themePreviewShowSnackbar;

  /// Message of the sample snackbar.
  ///
  /// In en, this message translates to:
  /// **'Ride booked'**
  String get themePreviewSnackbarMessage;

  /// Button label that opens a sample bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Open sheet'**
  String get themePreviewShowSheet;

  /// The app wordmark shown next to the logo.
  ///
  /// In en, this message translates to:
  /// **'rydr'**
  String get appWordmark;

  /// Screen reader label for a button that is busy.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get buttonLoadingSemantics;

  /// Title of the phone entry screen.
  ///
  /// In en, this message translates to:
  /// **'What\'s your phone number?'**
  String get phoneEntryTitle;

  /// Subtitle of the phone entry screen.
  ///
  /// In en, this message translates to:
  /// **'We\'ll text you a code to sign in or create your account.'**
  String get phoneEntrySubtitle;

  /// Label above the phone number field.
  ///
  /// In en, this message translates to:
  /// **'MOBILE NUMBER'**
  String get phoneEntryLabel;

  /// Helper text under the phone number field.
  ///
  /// In en, this message translates to:
  /// **'Standard SMS rates may apply.'**
  String get phoneEntrySmsNotice;

  /// Primary button on the phone entry screen.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get phoneEntrySendCode;

  /// Legal notice under the send button.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our {terms} and {privacy}.'**
  String phoneEntryTerms(String terms, String privacy);

  /// Name of the terms document, emphasized inside the legal notice.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsLabel;

  /// Name of the privacy policy, emphasized inside the legal notice.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLabel;

  /// Screen reader label of the country code button.
  ///
  /// In en, this message translates to:
  /// **'Country code: {country} {dialCode}'**
  String countryCodeButtonSemantics(String country, String dialCode);

  /// Title of the country picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get countryPickerTitle;

  /// Country name for an ISO code.
  ///
  /// In en, this message translates to:
  /// **'{isoCode, select, PK{Pakistan} IN{India} AE{United Arab Emirates} SA{Saudi Arabia} GB{United Kingdom} US{United States} other{{isoCode}}}'**
  String countryName(String isoCode);

  /// Inline error for an empty phone number.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number.'**
  String get phoneErrorEmpty;

  /// Inline error when the phone number has non-digit characters.
  ///
  /// In en, this message translates to:
  /// **'Use digits only.'**
  String get phoneErrorInvalidCharacters;

  /// Inline error for a short phone number.
  ///
  /// In en, this message translates to:
  /// **'That number is too short.'**
  String get phoneErrorTooShort;

  /// Inline error for a long phone number.
  ///
  /// In en, this message translates to:
  /// **'That number is too long.'**
  String get phoneErrorTooLong;

  /// Title of the OTP screen.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// Subtitle of the OTP screen.
  ///
  /// In en, this message translates to:
  /// **'We texted a {length}-digit code to {phoneNumber}.'**
  String otpSubtitle(int length, String phoneNumber);

  /// Button that goes back to change the phone number.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get otpEditNumber;

  /// Screen reader label of the code input.
  ///
  /// In en, this message translates to:
  /// **'Verification code, {count} of {length} digits entered'**
  String otpCodeSemantics(int count, int length);

  /// Countdown before the code can be resent.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String otpResendIn(String time);

  /// Button to request a new code.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResend;

  /// Privacy note on the OTP screen.
  ///
  /// In en, this message translates to:
  /// **'Your number is only shared with your driver during an active trip.'**
  String get otpPrivacyNote;

  /// Primary button on the OTP screen.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get otpVerify;

  /// Hint showing the simulated code.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: use code {code}'**
  String otpDemoHint(String code);

  /// Tooltip and screen reader label of back buttons.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// Title of the temporary home placeholder.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homePlaceholderTitle;

  /// Temporary home placeholder text.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {phoneNumber}'**
  String homePlaceholderSignedInAs(String phoneNumber);

  /// Temporary home placeholder sign out button.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get homePlaceholderSignOut;

  /// Temporary home placeholder link to the theme preview.
  ///
  /// In en, this message translates to:
  /// **'Theme preview'**
  String get homePlaceholderThemePreview;

  /// Tagline under the logo on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'Your city, on demand.'**
  String get splashTagline;

  /// Button that skips the onboarding slides.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Button that shows the next onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// Button on the last onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Screen reader label of the onboarding page indicator.
  ///
  /// In en, this message translates to:
  /// **'Slide {current} of {total}'**
  String onboardingSlideSemantics(int current, int total);

  /// Title of the first onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Book a ride in three taps.'**
  String get onboardingBookTitle;

  /// Body of the first onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Pick where you\'re going, compare bike, economy and comfort, and see the fare before you confirm.'**
  String get onboardingBookBody;

  /// Title of the second onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Track every turn, live.'**
  String get onboardingTrackTitle;

  /// Body of the second onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Watch your driver come to you in real time, then share the trip with anyone in one tap.'**
  String get onboardingTrackBody;

  /// Title of the third onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Pay your way. No surprises.'**
  String get onboardingPayTitle;

  /// Body of the third onboarding slide.
  ///
  /// In en, this message translates to:
  /// **'Cash or card, with a clear fare breakdown and a receipt for every trip.'**
  String get onboardingPayBody;

  /// Sample destination in the book slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Centaurus Mall'**
  String get onboardingPreviewDestination;

  /// Name of the bike ride type.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get rideTypeBike;

  /// Name of the economy ride type.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get rideTypeEconomy;

  /// Name of the comfort ride type.
  ///
  /// In en, this message translates to:
  /// **'Comfort'**
  String get rideTypeComfort;

  /// Sample pickup ETA in the book slide illustration.
  ///
  /// In en, this message translates to:
  /// **'4 min away'**
  String get onboardingPreviewEconomyEta;

  /// Sample bike fare in the book slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 240'**
  String get onboardingPreviewFareBike;

  /// Sample economy fare in the book slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 520'**
  String get onboardingPreviewFareEconomy;

  /// Sample comfort fare in the book slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 780'**
  String get onboardingPreviewFareComfort;

  /// Sample driver initials in the track slide illustration.
  ///
  /// In en, this message translates to:
  /// **'IK'**
  String get onboardingPreviewDriverInitials;

  /// Sample driver status in the track slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Imran is 3 min away'**
  String get onboardingPreviewDriverArriving;

  /// Sample vehicle in the track slide illustration.
  ///
  /// In en, this message translates to:
  /// **'White Corolla · LEB 4821'**
  String get onboardingPreviewVehicle;

  /// Sample ETA chip in the track slide illustration.
  ///
  /// In en, this message translates to:
  /// **'3 min'**
  String get onboardingPreviewEtaChip;

  /// Heading of the sample fare card in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Trip fare'**
  String get onboardingPreviewTripFare;

  /// Chip on the sample fare card in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Promo applied'**
  String get onboardingPreviewPromoApplied;

  /// Sample fare line in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Base + distance'**
  String get onboardingPreviewBaseDistance;

  /// Sample base fare amount in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 388'**
  String get onboardingPreviewBaseDistanceAmount;

  /// Sample fare line in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Time · 18 min'**
  String get onboardingPreviewTime;

  /// Sample time fare amount in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 126'**
  String get onboardingPreviewTimeAmount;

  /// Sample promo code in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'RYDR50'**
  String get onboardingPreviewPromoCode;

  /// Sample promo discount in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'−Rs 50'**
  String get onboardingPreviewPromoAmount;

  /// Total label on the sample fare card in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get onboardingPreviewTotal;

  /// Sample total in the pay slide illustration.
  ///
  /// In en, this message translates to:
  /// **'Rs 464'**
  String get onboardingPreviewTotalAmount;

  /// Cash payment method.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// Card payment method.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentMethodCard;

  /// Title of the role selection screen.
  ///
  /// In en, this message translates to:
  /// **'How will you use Rydr?'**
  String get roleSelectTitle;

  /// Subtitle of the role selection screen.
  ///
  /// In en, this message translates to:
  /// **'You can\'t switch later from this account.'**
  String get roleSelectSubtitle;

  /// Title of the rider role option.
  ///
  /// In en, this message translates to:
  /// **'I need rides'**
  String get roleRiderTitle;

  /// Body of the rider role option.
  ///
  /// In en, this message translates to:
  /// **'Book a bike, economy or comfort ride and track it live.'**
  String get roleRiderBody;

  /// Title of the driver role option.
  ///
  /// In en, this message translates to:
  /// **'I want to drive'**
  String get roleDriverTitle;

  /// Body of the driver role option.
  ///
  /// In en, this message translates to:
  /// **'Go online when you like, accept nearby trips and track earnings.'**
  String get roleDriverBody;

  /// Continue button when the rider role is selected.
  ///
  /// In en, this message translates to:
  /// **'Continue as rider'**
  String get roleContinueAsRider;

  /// Continue button when the driver role is selected.
  ///
  /// In en, this message translates to:
  /// **'Continue as driver'**
  String get roleContinueAsDriver;

  /// Screen reader label of the sign-up progress bar.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String roleSelectStepSemantics(int current, int total);

  /// Temporary home placeholder text for riders.
  ///
  /// In en, this message translates to:
  /// **'Signed in as a rider'**
  String get homeSignedInAsRider;

  /// Temporary home placeholder text for drivers.
  ///
  /// In en, this message translates to:
  /// **'Signed in as a driver'**
  String get homeSignedInAsDriver;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
