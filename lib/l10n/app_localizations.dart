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

  /// Screen reader label of the sign-up progress bar on the profile setup screen.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String profileSetupStepSemantics(int current, int total);

  /// Title of the rider profile setup screen.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get riderSetupTitle;

  /// Subtitle of the rider profile setup screen.
  ///
  /// In en, this message translates to:
  /// **'Drivers see your first name and photo when you book.'**
  String get riderSetupSubtitle;

  /// Label above the full name field.
  ///
  /// In en, this message translates to:
  /// **'FULL NAME'**
  String get profileNameLabel;

  /// Label above the email field.
  ///
  /// In en, this message translates to:
  /// **'EMAIL'**
  String get profileEmailLabel;

  /// Hint next to the email label that the field is optional.
  ///
  /// In en, this message translates to:
  /// **'(optional, for receipts)'**
  String get profileEmailOptional;

  /// Placeholder of the email field.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get profileEmailHint;

  /// Label above the verified phone number.
  ///
  /// In en, this message translates to:
  /// **'PHONE'**
  String get profilePhoneLabel;

  /// Badge next to the phone number the user signed in with.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profilePhoneVerified;

  /// Button that saves the profile.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get profileFinishSetup;

  /// Tooltip and screen reader label of the avatar button when there is no photo.
  ///
  /// In en, this message translates to:
  /// **'Add profile photo'**
  String get profileAddPhoto;

  /// Tooltip and screen reader label of the avatar button when there is a photo.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// Option in the photo source sheet that opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get profilePhotoTake;

  /// Option in the photo source sheet that opens the photo library.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get profilePhotoChoose;

  /// Snackbar shown when picking a profile photo failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get that photo. Please try again.'**
  String get profilePhotoError;

  /// Caption above the driver setup progress bar.
  ///
  /// In en, this message translates to:
  /// **'DRIVER SETUP · STEP {current} OF {total}'**
  String driverSetupStepLabel(int current, int total);

  /// Tooltip of the back button on the second driver setup step.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get driverSetupBack;

  /// Title of the first driver setup step.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get driverPersonalTitle;

  /// Subtitle of the first driver setup step.
  ///
  /// In en, this message translates to:
  /// **'Riders see your photo, first name and rating.'**
  String get driverPersonalSubtitle;

  /// Label above the CNIC field.
  ///
  /// In en, this message translates to:
  /// **'CNIC NUMBER'**
  String get profileCnicLabel;

  /// Placeholder of the CNIC field.
  ///
  /// In en, this message translates to:
  /// **'61101-4829173-5'**
  String get profileCnicHint;

  /// Label above the driving licence number field.
  ///
  /// In en, this message translates to:
  /// **'DRIVING LICENCE NO.'**
  String get profileLicenceLabel;

  /// Notice that driver documents are not verified.
  ///
  /// In en, this message translates to:
  /// **'Demo build: details are stored as text only and are never verified.'**
  String get driverDemoNotice;

  /// Button that moves to the vehicle step.
  ///
  /// In en, this message translates to:
  /// **'Next: your vehicle'**
  String get driverNextVehicle;

  /// Title of the second driver setup step.
  ///
  /// In en, this message translates to:
  /// **'Your vehicle'**
  String get driverVehicleTitle;

  /// Label above the ride type options.
  ///
  /// In en, this message translates to:
  /// **'RIDE TYPE'**
  String get profileRideTypeLabel;

  /// Short hint under the bike ride type option.
  ///
  /// In en, this message translates to:
  /// **'1 seat'**
  String get rideTypeBikeHint;

  /// Short hint under the economy ride type option.
  ///
  /// In en, this message translates to:
  /// **'4 seats'**
  String get rideTypeEconomyHint;

  /// Short hint under the comfort ride type option.
  ///
  /// In en, this message translates to:
  /// **'2018+'**
  String get rideTypeComfortHint;

  /// Label above the vehicle make field.
  ///
  /// In en, this message translates to:
  /// **'MAKE'**
  String get vehicleMakeLabel;

  /// Label above the vehicle model field.
  ///
  /// In en, this message translates to:
  /// **'MODEL'**
  String get vehicleModelLabel;

  /// Label above the vehicle colour swatches, with the selected colour name.
  ///
  /// In en, this message translates to:
  /// **'COLOUR · {color}'**
  String vehicleColorLabel(String color);

  /// Name of the white vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get vehicleColorWhite;

  /// Name of the black vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get vehicleColorBlack;

  /// Name of the silver vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get vehicleColorSilver;

  /// Name of the grey vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get vehicleColorGrey;

  /// Name of the red vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get vehicleColorRed;

  /// Name of the blue vehicle colour.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get vehicleColorBlue;

  /// Label above the number plate field.
  ///
  /// In en, this message translates to:
  /// **'NUMBER PLATE'**
  String get vehiclePlateLabel;

  /// Inline error for an empty name.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get profileErrorNameRequired;

  /// Inline error for a too short name.
  ///
  /// In en, this message translates to:
  /// **'Your name needs at least 2 letters.'**
  String get profileErrorNameTooShort;

  /// Inline error for a too long name.
  ///
  /// In en, this message translates to:
  /// **'Keep your name under 50 characters.'**
  String get profileErrorNameTooLong;

  /// Inline error for a name with unsupported characters.
  ///
  /// In en, this message translates to:
  /// **'Use letters, spaces, dots, hyphens and apostrophes only.'**
  String get profileErrorNameInvalid;

  /// Inline error for a malformed email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, like you@example.com.'**
  String get profileErrorEmailInvalid;

  /// Inline error for an empty CNIC.
  ///
  /// In en, this message translates to:
  /// **'Enter your CNIC number.'**
  String get profileErrorCnicRequired;

  /// Inline error for an incomplete or malformed CNIC.
  ///
  /// In en, this message translates to:
  /// **'Enter all 13 digits, like 61101-4829173-5'**
  String get profileErrorCnicInvalid;

  /// Inline error for an empty licence number.
  ///
  /// In en, this message translates to:
  /// **'Enter your driving licence number.'**
  String get profileErrorLicenceRequired;

  /// Inline error for a malformed licence number.
  ///
  /// In en, this message translates to:
  /// **'Use 4 to 20 letters, digits, spaces, dashes or slashes.'**
  String get profileErrorLicenceInvalid;

  /// Inline error for an empty vehicle make.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle make.'**
  String get vehicleErrorMakeRequired;

  /// Inline error for an empty vehicle model.
  ///
  /// In en, this message translates to:
  /// **'Enter the vehicle model.'**
  String get vehicleErrorModelRequired;

  /// Inline error for a too long vehicle make or model.
  ///
  /// In en, this message translates to:
  /// **'Use 30 characters or fewer.'**
  String get vehicleErrorTooLong;

  /// Inline error for an empty number plate.
  ///
  /// In en, this message translates to:
  /// **'Enter the number plate.'**
  String get vehicleErrorPlateRequired;

  /// Inline error for a malformed number plate.
  ///
  /// In en, this message translates to:
  /// **'Use 2 to 12 letters, digits, spaces or dashes.'**
  String get vehicleErrorPlateInvalid;

  /// Temporary home card line describing the driver vehicle.
  ///
  /// In en, this message translates to:
  /// **'{color} {make} {model} · {plate}'**
  String homeVehicleSummary(
    String color,
    String make,
    String model,
    String plate,
  );

  /// Temporary home card line with the driver ride type.
  ///
  /// In en, this message translates to:
  /// **'{rideType} driver'**
  String homeDriverRideType(String rideType);

  /// Retry button label of the shared error view.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorViewRetry;

  /// Title of the location permission screen before the user has decided.
  ///
  /// In en, this message translates to:
  /// **'Allow location access'**
  String get locationPermissionAskTitle;

  /// Intro line above the list of reasons for needing location.
  ///
  /// In en, this message translates to:
  /// **'Rydr uses your location only while the app is open to:'**
  String get locationPermissionAskBody;

  /// First reason for needing location.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup point automatically'**
  String get locationPermissionReasonPickup;

  /// Second reason for needing location.
  ///
  /// In en, this message translates to:
  /// **'Show drivers near you'**
  String get locationPermissionReasonDrivers;

  /// Third reason for needing location.
  ///
  /// In en, this message translates to:
  /// **'Track your trip live'**
  String get locationPermissionReasonTracking;

  /// Primary button that shows the system location permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Allow while using app'**
  String get locationPermissionAllow;

  /// Secondary button that skips the location permission request.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get locationPermissionNotNow;

  /// Title shown when location permission was denied and cannot be asked again.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off'**
  String get locationPermissionBlockedTitle;

  /// Body shown when location permission was denied and cannot be asked again.
  ///
  /// In en, this message translates to:
  /// **'Without it you\'ll need to type your pickup every time. You can turn it on in Settings → Rydr → Location.'**
  String get locationPermissionBlockedBody;

  /// Button that opens the app settings so the user can allow location.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get locationPermissionOpenSettings;

  /// Title shown when the device location switch is off.
  ///
  /// In en, this message translates to:
  /// **'Location services are off'**
  String get locationServicesOffTitle;

  /// Body shown when the device location switch is off.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services on your device so Rydr can find your pickup point, or enter it manually.'**
  String get locationServicesOffBody;

  /// Button that opens the device location settings.
  ///
  /// In en, this message translates to:
  /// **'Open location settings'**
  String get locationServicesOpenSettings;

  /// Button that skips location and continues to the map without it.
  ///
  /// In en, this message translates to:
  /// **'Enter pickup manually'**
  String get locationPermissionEnterManually;

  /// Error shown when checking or tracking the location fails.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get your location. Please try again.'**
  String get locationErrorMessage;

  /// Snackbar shown when the settings screen could not be opened.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open Settings. Please open it yourself and turn on location for Rydr.'**
  String get locationSettingsOpenFailed;

  /// Greeting above Where to? using the time of day and the rider first name.
  ///
  /// In en, this message translates to:
  /// **'{period, select, morning{Good morning, {name}} afternoon{Good afternoon, {name}} other{Good evening, {name}}}'**
  String riderHomeGreeting(String period, String name);

  /// Greeting above Where to? when the rider has no name yet.
  ///
  /// In en, this message translates to:
  /// **'{period, select, morning{Good morning} afternoon{Good afternoon} other{Good evening}}'**
  String riderHomeGreetingNoName(String period);

  /// Title of the destination sheet on the rider home.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get riderHomeWhereTo;

  /// Hint of the destination search row.
  ///
  /// In en, this message translates to:
  /// **'Search destination'**
  String get riderHomeSearchHint;

  /// Label of the pick-on-map affordance in the search row.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get riderHomePickOnMap;

  /// Pill on the map showing how many drivers are close.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 driver nearby} other{{count} drivers nearby}}'**
  String riderHomeDriversNearby(int count);

  /// Pill text while nearby drivers load.
  ///
  /// In en, this message translates to:
  /// **'Finding drivers…'**
  String get riderHomeFindingDrivers;

  /// Pill text when no drivers are close.
  ///
  /// In en, this message translates to:
  /// **'No drivers nearby'**
  String get riderHomeNoDrivers;

  /// Pill text when nearby drivers failed to load; tapping retries.
  ///
  /// In en, this message translates to:
  /// **'Drivers unavailable · Retry'**
  String get riderHomeDriversUnavailable;

  /// Chip shown while waiting for the first location fix.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get riderHomeFindingLocation;

  /// Chip shown when location is unavailable; tapping reopens the prompt.
  ///
  /// In en, this message translates to:
  /// **'Location off · Turn on'**
  String get riderHomeLocationOff;

  /// Tooltip and screen reader label of the menu button on the map.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get riderHomeMenuTooltip;

  /// Tooltip and screen reader label of the avatar button on the map.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get riderHomeProfileTooltip;

  /// Tooltip and screen reader label of the recenter button.
  ///
  /// In en, this message translates to:
  /// **'Recenter on my location'**
  String get riderHomeRecenterTooltip;

  /// Screen reader label of the rider home loading indicator.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get riderHomeLoadingSemantics;

  /// Sign out button in the rider menu.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get riderMenuSignOut;

  /// Debug-only link in the rider menu.
  ///
  /// In en, this message translates to:
  /// **'Theme preview'**
  String get riderMenuThemePreview;

  /// Map data credit; a copyright sign is added automatically.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap contributors'**
  String get mapAttributionOsm;

  /// Basemap tiles credit; a copyright sign is added automatically.
  ///
  /// In en, this message translates to:
  /// **'CARTO'**
  String get mapAttributionCarto;

  /// Tooltip of the back button on the place search and map pick screens.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get placeSearchBack;

  /// Screen reader label of the pickup field.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get placeSearchPickupLabel;

  /// Hint of the pickup field.
  ///
  /// In en, this message translates to:
  /// **'Search pickup'**
  String get placeSearchPickupHint;

  /// Screen reader label of the drop-off field.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get placeSearchDropoffLabel;

  /// Hint of the drop-off field.
  ///
  /// In en, this message translates to:
  /// **'Search destination'**
  String get placeSearchDropoffHint;

  /// Hint of the search field when choosing the Home place.
  ///
  /// In en, this message translates to:
  /// **'Search for your home'**
  String get placeSearchHomeHint;

  /// Hint of the search field when choosing the Work place.
  ///
  /// In en, this message translates to:
  /// **'Search for your work'**
  String get placeSearchWorkHint;

  /// Label of the pickup when it follows the rider position.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get placeSearchCurrentLocation;

  /// List row that sets the pickup back to the rider position.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get placeSearchUseCurrentLocation;

  /// Tooltip of the clear button inside a search field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get placeSearchClear;

  /// Chip that opens the map pin picker.
  ///
  /// In en, this message translates to:
  /// **'Choose on map'**
  String get placeSearchChooseOnMap;

  /// Header above the search results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get placeSearchResultsHeader;

  /// Header above the recent destinations.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get placeSearchRecentHeader;

  /// Title shown when a search has no results.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get placeSearchEmptyTitle;

  /// Body shown when a search has no results.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try a nearby landmark.'**
  String get placeSearchEmptyBody;

  /// Screen reader label of the search loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Searching for places'**
  String get placeSearchLoadingSemantics;

  /// Name of the saved Home place.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get savedPlaceHome;

  /// Name of the saved Work place.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get savedPlaceWork;

  /// Subtitle of a saved place that has not been set yet.
  ///
  /// In en, this message translates to:
  /// **'Tap to set'**
  String get savedPlaceNotSet;

  /// Screen reader hint of a saved place that is already set.
  ///
  /// In en, this message translates to:
  /// **'Hold to change'**
  String get savedPlaceChangeHint;

  /// A distance in metres.
  ///
  /// In en, this message translates to:
  /// **'{amount} m'**
  String distanceMeters(String amount);

  /// A distance in kilometres.
  ///
  /// In en, this message translates to:
  /// **'{amount} km'**
  String distanceKilometers(String amount);

  /// Label above the address on the map pick screen when choosing the pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickOnMapLabelPickup;

  /// Label above the address on the map pick screen when choosing the drop-off.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get pickOnMapLabelDropoff;

  /// Confirm button when choosing the pickup on the map.
  ///
  /// In en, this message translates to:
  /// **'Confirm pickup'**
  String get pickOnMapConfirmPickup;

  /// Confirm button when choosing the drop-off on the map.
  ///
  /// In en, this message translates to:
  /// **'Confirm drop-off'**
  String get pickOnMapConfirmDropoff;

  /// Confirm button when choosing Home on the map.
  ///
  /// In en, this message translates to:
  /// **'Set as Home'**
  String get pickOnMapSetHome;

  /// Confirm button when choosing Work on the map.
  ///
  /// In en, this message translates to:
  /// **'Set as Work'**
  String get pickOnMapSetWork;

  /// Banner on the map pick screen.
  ///
  /// In en, this message translates to:
  /// **'Move the map to place the pin'**
  String get pickOnMapMoving;

  /// Shown while the address under the pin is being looked up.
  ///
  /// In en, this message translates to:
  /// **'Finding address…'**
  String get pickOnMapFinding;

  /// Shown when the address under the pin could not be found.
  ///
  /// In en, this message translates to:
  /// **'Address unavailable'**
  String get pickOnMapAddressUnavailable;

  /// Name given to a pin whose address could not be found.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get pickOnMapPinnedLocation;

  /// Distance from the pickup to the pin.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String pickOnMapDistanceAway(String distance);

  /// Shown in the trip summary when there is no pickup.
  ///
  /// In en, this message translates to:
  /// **'Choose pickup'**
  String get tripSummaryChoosePickup;

  /// Subtitle of the current-location pickup while its address is still being looked up.
  ///
  /// In en, this message translates to:
  /// **'Finding address…'**
  String get tripSummaryFindingAddress;

  /// Subtitle of the current-location pickup after its address lookup failed.
  ///
  /// In en, this message translates to:
  /// **'Address unavailable'**
  String get tripSummaryAddressUnavailable;

  /// Tooltip of the button that clears the trip.
  ///
  /// In en, this message translates to:
  /// **'Clear trip'**
  String get tripSummaryClear;

  /// Screen reader hint of the pickup row in the trip summary.
  ///
  /// In en, this message translates to:
  /// **'Change pickup'**
  String get tripSummaryEditPickup;

  /// Screen reader hint of the drop-off row in the trip summary.
  ///
  /// In en, this message translates to:
  /// **'Change drop-off'**
  String get tripSummaryEditDropoff;

  /// Heading of the trip sheet with the ride types.
  ///
  /// In en, this message translates to:
  /// **'Choose a ride'**
  String get rideOptionsTitle;

  /// When the rider would arrive, shown beside the route stats.
  ///
  /// In en, this message translates to:
  /// **'Arrive by {time}'**
  String rideOptionsArriveBy(String time);

  /// Route distance and driving time, for example "6.4 km · 18 min".
  ///
  /// In en, this message translates to:
  /// **'{distance} · {duration}'**
  String rideOptionsRouteStats(String distance, String duration);

  /// A driving time under one hour.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String tripDurationMinutes(int minutes);

  /// A driving time of one hour or more.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String tripDurationHoursMinutes(int hours, int minutes);

  /// Seats of a ride type.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String rideOptionSeats(int count);

  /// How soon the nearest driver reaches the pickup.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min away'**
  String rideOptionEtaAway(int minutes);

  /// Shown on a ride type when no driver of that type is close.
  ///
  /// In en, this message translates to:
  /// **'No drivers nearby'**
  String get rideOptionNoDrivers;

  /// Short note on the bike ride type.
  ///
  /// In en, this message translates to:
  /// **'fastest'**
  String get rideOptionBikeTagline;

  /// Short note on the comfort ride type.
  ///
  /// In en, this message translates to:
  /// **'newer cars'**
  String get rideOptionComfortTagline;

  /// Pickup ETA and a short note on a ride type.
  ///
  /// In en, this message translates to:
  /// **'{eta} · {tagline}'**
  String rideOptionDetail(String eta, String tagline);

  /// Label of the confirm button with the selected ride type and its fare.
  ///
  /// In en, this message translates to:
  /// **'Confirm {rideType} · {fare}'**
  String rideOptionsConfirm(String rideType, String fare);

  /// Label of the confirm button while no fare is available yet.
  ///
  /// In en, this message translates to:
  /// **'Confirm ride'**
  String get rideOptionsConfirmIdle;

  /// Title of the ride screen app bar.
  ///
  /// In en, this message translates to:
  /// **'Your ride'**
  String get rideScreenTitle;

  /// Screen reader label while the ride screen loads.
  ///
  /// In en, this message translates to:
  /// **'Loading your ride'**
  String get rideLoadingSemantics;

  /// Heading shown when the ride on the ride screen does not exist.
  ///
  /// In en, this message translates to:
  /// **'Ride not found'**
  String get rideNotFoundTitle;

  /// Body shown when the ride on the ride screen does not exist.
  ///
  /// In en, this message translates to:
  /// **'This ride is no longer available.'**
  String get rideNotFoundMessage;

  /// Button that leaves the ride screen for the rider home.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get rideBackToHome;

  /// A saved card, by brand and last four digits.
  ///
  /// In en, this message translates to:
  /// **'{brand} •••• {last4}'**
  String paymentMethodSavedCard(String brand, String last4);

  /// Screen reader label of the trip sheet handle while the sheet is collapsed.
  ///
  /// In en, this message translates to:
  /// **'Show trip details and all rides'**
  String get tripSheetExpand;

  /// Screen reader label of the trip sheet handle while the sheet is expanded.
  ///
  /// In en, this message translates to:
  /// **'Collapse trip details'**
  String get tripSheetCollapse;

  /// Shown when the trip has no route.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a route for this trip. Try a different pickup or drop-off.'**
  String get rideOptionsNoRoute;

  /// Shown when pickup and drop-off are under 100 m apart.
  ///
  /// In en, this message translates to:
  /// **'Pickup and drop-off are too close for a ride. Choose a drop-off farther away.'**
  String get rideOptionsTooClose;

  /// Shown while the trip has no pickup.
  ///
  /// In en, this message translates to:
  /// **'Choose a pickup to see ride options.'**
  String get rideOptionsNeedPickup;

  /// Screen reader label of the ride options skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading ride options'**
  String get rideOptionsLoadingSemantics;

  /// Screen reader label of the payment row in the trip sheet.
  ///
  /// In en, this message translates to:
  /// **'Payment method, {method}'**
  String paymentMethodRowSemantics(String method);

  /// Screen reader hint for what tapping the payment row does.
  ///
  /// In en, this message translates to:
  /// **'change payment method'**
  String get paymentMethodChangeHint;

  /// Title of the payment method picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentMethodSheetTitle;

  /// Subtitle of the cash option in the payment picker.
  ///
  /// In en, this message translates to:
  /// **'Pay the driver at drop-off'**
  String get paymentMethodCashDetail;

  /// Subtitle of a saved card in the payment picker.
  ///
  /// In en, this message translates to:
  /// **'Demo card · no real charge'**
  String get paymentMethodCardDetail;

  /// Button that closes the payment picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get paymentMethodSheetDone;

  /// Screen reader label of the payment methods skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading payment methods'**
  String get paymentMethodsLoadingSemantics;

  /// A money amount in rupees.
  ///
  /// In en, this message translates to:
  /// **'Rs {amount}'**
  String fareAmount(int amount);

  /// Heading while matching a requested ride.
  ///
  /// In en, this message translates to:
  /// **'Finding your driver'**
  String get rideSearchingTitle;

  /// Matching description using the localized ride type.
  ///
  /// In en, this message translates to:
  /// **'Matching you with the nearest {rideType} …'**
  String rideSearchingMessage(String rideType);

  /// Opens the cancellation sheet.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get rideCancelRequest;

  /// Cancellation sheet heading.
  ///
  /// In en, this message translates to:
  /// **'Cancel this ride?'**
  String get rideCancelTitle;

  /// Explanation above cancellation reasons.
  ///
  /// In en, this message translates to:
  /// **'Tell us why. It helps us match you better.'**
  String get rideCancelSubtitle;

  /// Fee explanation before driver arrival.
  ///
  /// In en, this message translates to:
  /// **'No fee. Your driver hasn\'t arrived yet.'**
  String get rideCancelNoFee;

  /// Late cancellation fee, formatted as money.
  ///
  /// In en, this message translates to:
  /// **'A cancellation fee of {fee} applies because your driver has arrived.'**
  String rideCancelFee(String fee);

  /// Cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'Driver is taking too long'**
  String get rideCancelReasonSlow;

  /// Cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'My plans changed'**
  String get rideCancelReasonPlans;

  /// Cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'Booked by mistake'**
  String get rideCancelReasonMistake;

  /// Cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'Wrong pickup location'**
  String get rideCancelReasonPickup;

  /// Cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get rideCancelReasonOther;

  /// Dismisses cancellation sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep my ride'**
  String get rideKeepRide;

  /// Confirms selected cancellation reason.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get rideCancelConfirm;

  /// Cancellation success snackbar.
  ///
  /// In en, this message translates to:
  /// **'Ride cancelled'**
  String get rideCancelled;

  /// Title of the status banner while the driver heads to the pickup.
  ///
  /// In en, this message translates to:
  /// **'Driver is on the way'**
  String get rideBannerOnTheWayTitle;

  /// Subtitle of the status banner naming where the rider meets the driver.
  ///
  /// In en, this message translates to:
  /// **'Meet at {pickup}'**
  String rideBannerMeetAt(String pickup);

  /// Title of the status banner once the driver has reached the pickup.
  ///
  /// In en, this message translates to:
  /// **'{name} has arrived'**
  String rideBannerArrivedTitle(String name);

  /// Title of the status banner at the pickup when the driver's name is not available.
  ///
  /// In en, this message translates to:
  /// **'Your driver has arrived'**
  String get rideBannerArrivedFallback;

  /// Subtitle of the arrived banner telling the rider which car to look for.
  ///
  /// In en, this message translates to:
  /// **'Look for a {colour} {model}'**
  String rideBannerLookFor(String colour, String model);

  /// Label above the large number plate shown when the driver has arrived.
  ///
  /// In en, this message translates to:
  /// **'Match this plate'**
  String get rideMatchPlate;

  /// Label of the countdown of free waiting time at the pickup.
  ///
  /// In en, this message translates to:
  /// **'Free waiting time'**
  String get rideFreeWaiting;

  /// Shown in place of the countdown once the free waiting time has run out.
  ///
  /// In en, this message translates to:
  /// **'Free waiting time is over'**
  String get rideFreeWaitingOver;

  /// Cancel button once the driver has arrived, naming the late cancellation fee.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride · {fee} fee applies'**
  String rideCancelWithFee(String fee);

  /// Unit shown under the arrival minutes in the status banner.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get rideEtaMinutesUnit;

  /// Screen reader label of the driver's arrival estimate.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Arriving in 1 minute} other{Arriving in {minutes} minutes}}'**
  String rideEtaSemantics(int minutes);

  /// Name shown when the driver's details cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Your driver'**
  String get rideDriverFallbackName;

  /// Screen reader label of the driver's rating.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String rideDriverRatingSemantics(String rating);

  /// The driver's vehicle: make, model and colour.
  ///
  /// In en, this message translates to:
  /// **'{make} {model} · {colour}'**
  String rideVehicleLine(String make, String model, String colour);

  /// Screen reader label of the vehicle's number plate.
  ///
  /// In en, this message translates to:
  /// **'Number plate {plate}'**
  String ridePlateSemantics(String plate);

  /// Screen reader label of the driver card skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading driver details'**
  String get rideDriverLoadingSemantics;

  /// Tooltip and screen reader label of the button that recenters the trip map on the car and pickup.
  ///
  /// In en, this message translates to:
  /// **'Recenter map'**
  String get rideRecenterTooltip;

  /// Shown when the driver's live position cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Live location unavailable'**
  String get rideLocationUnavailable;

  /// Opens the cancellation sheet from the driver card.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get rideCancelTrip;

  /// Search timeout heading.
  ///
  /// In en, this message translates to:
  /// **'No drivers available'**
  String get rideNoDriverTitle;

  /// Search timeout explanation.
  ///
  /// In en, this message translates to:
  /// **'All nearby {rideType} drivers are busy right now. You weren\'t charged.'**
  String rideNoDriverMessage(String rideType);

  /// Placeholder for later trip milestones.
  ///
  /// In en, this message translates to:
  /// **'Your trip is updating.'**
  String get rideStatusPlaceholder;

  /// Tooltip and screen reader label of the menu button on the driver home map.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get driverMenuTooltip;

  /// Small label above the driver's earnings for the day on the driver home map.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get driverTodayLabel;

  /// Shown in place of a driver statistic that is not available yet.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get driverStatUnavailable;

  /// Screen reader text read after a statistic name when its value is not available yet.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get driverStatUnavailableSemantics;

  /// Label of the driver's trips-today statistic tile.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get driverStatTrips;

  /// Label of the driver's time-online statistic tile.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get driverStatOnline;

  /// Label of the driver's rating statistic tile.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get driverStatRating;

  /// How long a driver was online, in hours and minutes, for example 4h 12m.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String onlineDurationHoursMinutes(int hours, int minutes);

  /// How long a driver was online when it is under an hour, for example 35m.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String onlineDurationMinutes(int minutes);

  /// Title of the driver status header while online.
  ///
  /// In en, this message translates to:
  /// **'You\'re online'**
  String get driverStatusOnlineTitle;

  /// Title of the driver status header while offline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get driverStatusOfflineTitle;

  /// Title of the driver status header while going online.
  ///
  /// In en, this message translates to:
  /// **'Going online…'**
  String get driverStatusGoingOnline;

  /// Title of the driver status header while going offline.
  ///
  /// In en, this message translates to:
  /// **'Going offline…'**
  String get driverStatusGoingOffline;

  /// Subtitle of the driver status header while online.
  ///
  /// In en, this message translates to:
  /// **'Looking for trips nearby'**
  String get driverStatusOnlineSubtitle;

  /// Subtitle of the driver status header while offline.
  ///
  /// In en, this message translates to:
  /// **'Go online to start receiving trips'**
  String get driverStatusOfflineSubtitle;

  /// Subtitle of the driver status header after the driver accepted a request.
  ///
  /// In en, this message translates to:
  /// **'Trip accepted'**
  String get driverStatusTripAccepted;

  /// Heading of the incoming ride request sheet, with the ride type.
  ///
  /// In en, this message translates to:
  /// **'New request · {rideType}'**
  String incomingRequestTitle(String rideType);

  /// How the rider pays and how long the requested trip is, for example 'Cash · 6.4 km · 18 min trip'.
  ///
  /// In en, this message translates to:
  /// **'{payment} · {distance} · {duration} trip'**
  String incomingRequestTripSummary(
    String payment,
    String distance,
    String duration,
  );

  /// Label above the pickup place of a request, with how far it is from the driver.
  ///
  /// In en, this message translates to:
  /// **'Pickup · {distance} away'**
  String incomingRequestPickupLabel(String distance);

  /// Label above the drop-off place of an incoming request.
  ///
  /// In en, this message translates to:
  /// **'Drop-off'**
  String get incomingRequestDropoffLabel;

  /// Screen reader label of the countdown ring of an incoming request.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second left to respond} other{{seconds} seconds left to respond}}'**
  String incomingRequestCountdownSemantics(int seconds);

  /// Spoken by screen readers when a new ride request appears in front of the driver, with the ride type and the fare.
  ///
  /// In en, this message translates to:
  /// **'New {rideType} request, {fare}'**
  String incomingRequestAnnouncement(String rideType, String fare);

  /// Button that accepts the incoming ride request.
  ///
  /// In en, this message translates to:
  /// **'Accept ride'**
  String get incomingRequestAccept;

  /// Button that declines the incoming ride request.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get incomingRequestDecline;

  /// Message when another driver took the request or the rider cancelled it.
  ///
  /// In en, this message translates to:
  /// **'That request is no longer available.'**
  String get incomingRequestUnavailable;

  /// Message when the countdown ended and the request was declined automatically.
  ///
  /// In en, this message translates to:
  /// **'Request declined because time ran out.'**
  String get incomingRequestTimedOut;

  /// Button that puts the driver online.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get driverGoOnline;

  /// Button that puts the driver offline.
  ///
  /// In en, this message translates to:
  /// **'Go offline'**
  String get driverGoOffline;

  /// Message when the driver tries to go online without location permission.
  ///
  /// In en, this message translates to:
  /// **'Allow location to go online and receive trips.'**
  String get driverLocationDenied;

  /// Message when the driver tries to go online with device location switched off.
  ///
  /// In en, this message translates to:
  /// **'Turn on your device location to go online.'**
  String get driverLocationServicesOff;

  /// Snackbar action that opens the system settings so the driver can fix location access.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get driverLocationSettingsAction;

  /// Title of the status banner while the rider is on the way to the drop-off.
  ///
  /// In en, this message translates to:
  /// **'Trip in progress'**
  String get rideBannerTripTitle;

  /// Title of the status banner once the trip has ended.
  ///
  /// In en, this message translates to:
  /// **'Trip completed'**
  String get rideBannerCompletedTitle;

  /// Heading of the trip sheet naming the drop-off while the trip is in progress.
  ///
  /// In en, this message translates to:
  /// **'Arriving at {place}'**
  String rideArrivingAt(String place);

  /// Estimated clock time of arrival at the drop-off, for example ETA 3:45 PM.
  ///
  /// In en, this message translates to:
  /// **'ETA {time}'**
  String rideArrivalTime(String time);

  /// Screen reader value of the trip progress bar.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the trip done'**
  String rideTripProgressSemantics(int percent);

  /// Heading of the sheet shown when the trip is completed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve arrived'**
  String get rideCompletedTitle;

  /// Payment line on the completed sheet when the rider pays cash.
  ///
  /// In en, this message translates to:
  /// **'Pay {fare} in cash to your driver'**
  String rideCompletedPayCash(String fare);

  /// Payment line on the completed sheet when the rider pays by card.
  ///
  /// In en, this message translates to:
  /// **'{fare} charged to your card'**
  String rideCompletedPaidCard(String fare);

  /// Button on the completed sheet that returns to the home screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get rideDone;

  /// Label of the button that phones the driver.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get rideCall;

  /// Label of the button that will open the chat with the driver.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get rideMessage;

  /// Label of the button that shares the trip summary.
  ///
  /// In en, this message translates to:
  /// **'Share trip'**
  String get rideShareTrip;

  /// Label of the button on the trip sheet that shares the trip summary.
  ///
  /// In en, this message translates to:
  /// **'Share live trip'**
  String get rideShareLiveTrip;

  /// Label of the emergency button during the trip.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get rideSos;

  /// Tooltip and screen reader label of the SOS button.
  ///
  /// In en, this message translates to:
  /// **'Call emergency services ({number})'**
  String rideSosTooltip(String number);

  /// Snackbar shown when the Message button is tapped before chat exists.
  ///
  /// In en, this message translates to:
  /// **'Chat is coming in the next update'**
  String get rideChatComingSoon;

  /// Tooltip of the Call button when the driver has no phone number.
  ///
  /// In en, this message translates to:
  /// **'Phone number unavailable'**
  String get rideCallUnavailable;

  /// Text shared from the trip screen when the driver is known.
  ///
  /// In en, this message translates to:
  /// **'I\'m on a Rydr trip with {driver} in a {vehicle} ({plate}) from {pickup} to {dropoff}.'**
  String rideShareMessage(
    String driver,
    String vehicle,
    String plate,
    String pickup,
    String dropoff,
  );

  /// Text shared from the trip screen when the driver details are not available.
  ///
  /// In en, this message translates to:
  /// **'I\'m on a Rydr trip from {pickup} to {dropoff}.'**
  String rideShareMessageNoDriver(String pickup, String dropoff);

  /// Snackbar shown when the phone app could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone app'**
  String get rideCallFailed;

  /// Snackbar shown when the share sheet could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing'**
  String get rideShareFailed;

  /// Snackbar shown when the maps app could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open maps'**
  String get rideDirectionsFailed;

  /// Status pill of the driver trip screen while the driver drives to the pickup.
  ///
  /// In en, this message translates to:
  /// **'Heading to pickup'**
  String get driverTripHeading;

  /// Status pill of the driver trip screen once the driver is at the pickup.
  ///
  /// In en, this message translates to:
  /// **'At pickup · waiting for rider'**
  String get driverTripAtPickup;

  /// Status pill of the driver trip screen while the rider is in the car.
  ///
  /// In en, this message translates to:
  /// **'On trip'**
  String get driverTripOnTrip;

  /// Label above the pickup address on the driver's way to the rider.
  ///
  /// In en, this message translates to:
  /// **'Picking up'**
  String get driverTripPickingUp;

  /// Time and distance left, for example "6 min · 2.4 km".
  ///
  /// In en, this message translates to:
  /// **'{eta} · {distance}'**
  String driverTripEtaDistance(String eta, String distance);

  /// Button that opens turn-by-turn directions to the pickup in the maps app.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get driverTripOpenInMaps;

  /// Button the driver taps on reaching the pickup.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get driverTripArrived;

  /// Button and snackbar action that tries again to set off for the pickup after it failed.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get driverTripRetry;

  /// Hint above the slider that starts the trip, asking the driver to check who is getting in.
  ///
  /// In en, this message translates to:
  /// **'Confirm the rider before starting'**
  String get driverTripConfirmRider;

  /// Label of the slider that starts the trip.
  ///
  /// In en, this message translates to:
  /// **'Slide to start trip'**
  String get driverTripSlideToStart;

  /// Label above the drop-off address while the trip is in progress.
  ///
  /// In en, this message translates to:
  /// **'Dropping off'**
  String get driverTripDroppingOff;

  /// Label of the fare tile on the driver trip sheet.
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get driverTripFare;

  /// Label of the tile showing how long the trip has been running.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get driverTripElapsed;

  /// Label of the tile showing the ride type.
  ///
  /// In en, this message translates to:
  /// **'Ride type'**
  String get driverTripRideType;

  /// Fare and how the rider pays, for example "Rs 520 · Cash".
  ///
  /// In en, this message translates to:
  /// **'{fare} · {method}'**
  String driverTripFareMethod(String fare, String method);

  /// Button the driver taps once the rider has been dropped off.
  ///
  /// In en, this message translates to:
  /// **'Complete trip'**
  String get driverTripComplete;

  /// Snackbar shown to the driver when the rider cancels before the trip starts.
  ///
  /// In en, this message translates to:
  /// **'The rider cancelled this trip'**
  String get driverTripRiderCancelled;

  /// Button on the card-payment completion screen that returns to the driver home.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get driverTripDone;

  /// Heading of the completion screen, with the drop-off place.
  ///
  /// In en, this message translates to:
  /// **'Trip completed · {place}'**
  String collectCashCompleted(String place);

  /// Label above the fare the driver must collect in cash.
  ///
  /// In en, this message translates to:
  /// **'Collect from rider'**
  String get collectCashFrom;

  /// Distance, time taken and ride type of the finished trip, for example "6.4 km · 18 min · Economy".
  ///
  /// In en, this message translates to:
  /// **'{distance} · {duration} · {type}'**
  String collectCashTripStats(String distance, String duration, String type);

  /// Line of the payout breakdown showing the whole fare.
  ///
  /// In en, this message translates to:
  /// **'Trip fare'**
  String get collectCashTripFare;

  /// Line of the payout breakdown showing the platform commission; a demo figure.
  ///
  /// In en, this message translates to:
  /// **'Rydr commission (demo {percent}%)'**
  String collectCashCommission(int percent);

  /// The commission amount on the payout breakdown, shown as a deduction with a minus sign.
  ///
  /// In en, this message translates to:
  /// **'−{amount}'**
  String collectCashCommissionAmount(String amount);

  /// Line of the payout breakdown showing what the driver keeps.
  ///
  /// In en, this message translates to:
  /// **'You earn'**
  String get collectCashYouEarn;

  /// Button the driver taps after collecting the cash fare.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get collectCashReceived;

  /// Message on the completion screen when the rider paid by card, so nothing is collected.
  ///
  /// In en, this message translates to:
  /// **'Paid by card'**
  String get collectCashPaidByCard;

  /// Account menu entry that opens the driver's earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get menuEarnings;

  /// Account menu entry that opens the driver's trip history.
  ///
  /// In en, this message translates to:
  /// **'Trip history'**
  String get menuTripHistory;

  /// Title of the driver's earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get earningsTitle;

  /// Segment of the earnings period toggle showing today only.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get earningsToday;

  /// Segment of the earnings period toggle showing the last seven days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get earningsLast7Days;

  /// Caption above the earnings total when the period is today.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String earningsHeroToday(String date);

  /// Caption above the earnings total when the period is the last seven days; the first and last day.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String earningsHeroRange(String start, String end);

  /// Footnote under the driver's earnings total saying it is net of the commission and includes tips, while trip fares elsewhere are shown in full.
  ///
  /// In en, this message translates to:
  /// **'After the {percent}% Rydr fee, tips included'**
  String earningsHeroNote(int percent);

  /// Screen reader description of the daily earnings bar chart, naming the day with the highest earnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings for the last 7 days. Best day: {day}, {amount}'**
  String earningsChartSemantics(String day, String amount);

  /// Screen reader description of the daily earnings bar chart when every day is zero.
  ///
  /// In en, this message translates to:
  /// **'Earnings for the last 7 days. No earnings yet'**
  String get earningsChartSemanticsNone;

  /// Label of the trips statistic tile on the earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get earningsStatTrips;

  /// Label of the time-online statistic tile on the earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get earningsStatOnline;

  /// Label of the average-fare statistic tile on the earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Avg fare'**
  String get earningsStatAvgFare;

  /// Heading above the driver's latest trips on the earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Recent trips'**
  String get earningsRecentTrips;

  /// Link under the recent trips that opens the full trip history.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get earningsSeeAll;

  /// Title of the earnings screen when there is no completed trip in the last seven days.
  ///
  /// In en, this message translates to:
  /// **'No earnings yet'**
  String get earningsEmptyTitle;

  /// Message of the earnings screen when there is no completed trip in the last seven days.
  ///
  /// In en, this message translates to:
  /// **'Complete a trip and your earnings will show up here.'**
  String get earningsEmptyMessage;

  /// Button on the empty earnings screen that returns to the driver home.
  ///
  /// In en, this message translates to:
  /// **'Go online'**
  String get earningsEmptyAction;

  /// Message of the earnings screen when loading failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your earnings.'**
  String get earningsErrorTitle;

  /// Screen reader text for the earnings loading placeholder.
  ///
  /// In en, this message translates to:
  /// **'Loading earnings'**
  String get earningsLoadingSemantics;

  /// Title of the driver's trip history screen.
  ///
  /// In en, this message translates to:
  /// **'Trip history'**
  String get driverTripsTitle;

  /// Trip history filter showing every trip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tripFilterAll;

  /// Trip history filter showing completed trips.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tripFilterCompleted;

  /// Trip history filter showing cancelled trips.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tripFilterCancelled;

  /// Header above the trips of the current day in the driver's trip history.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get driverTripsToday;

  /// Header above the trips of the previous day in the driver's trip history.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get driverTripsYesterday;

  /// Number of trips on one day, shown in the day header of the driver's trip history.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String driverTripsDayCount(int count);

  /// Pickup and drop-off names of a trip row in the driver's trip history.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String driverTripRoute(String from, String to);

  /// Time and distance under a completed trip row when the rider has not rated the driver.
  ///
  /// In en, this message translates to:
  /// **'{time} · {distance}'**
  String driverTripMeta(String time, String distance);

  /// Time, distance and the rider's star rating under a completed trip row.
  ///
  /// In en, this message translates to:
  /// **'{time} · {distance} · ★ {stars}'**
  String driverTripMetaRated(String time, String distance, int stars);

  /// Text under a trip row that the rider cancelled.
  ///
  /// In en, this message translates to:
  /// **'Rider cancelled'**
  String get driverTripRowRiderCancelled;

  /// Text under a trip row that the driver cancelled.
  ///
  /// In en, this message translates to:
  /// **'You cancelled'**
  String get driverTripRowYouCancelled;

  /// Shown in place of the payment method on a cancelled trip, which was not paid.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get paymentNone;

  /// Title shown when the selected trip history filter matches no trip.
  ///
  /// In en, this message translates to:
  /// **'No trips here'**
  String get driverTripsEmptyTitle;

  /// Message shown when the selected trip history filter matches no trip.
  ///
  /// In en, this message translates to:
  /// **'Trips you complete or cancel will show up here.'**
  String get driverTripsEmptyMessage;

  /// Message of the trip history screen when loading failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your trips.'**
  String get driverTripsErrorTitle;

  /// Screen reader text for the trip history loading placeholder.
  ///
  /// In en, this message translates to:
  /// **'Loading trips'**
  String get driverTripsLoadingSemantics;

  /// Tooltip of the today's earnings pill on the driver home, which opens the earnings screen.
  ///
  /// In en, this message translates to:
  /// **'Open earnings'**
  String get driverEarningsPillTooltip;

  /// Account menu entry that opens the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your dashboard'**
  String get menuRiderDashboard;

  /// Title of the rider dashboard screen.
  ///
  /// In en, this message translates to:
  /// **'Your dashboard'**
  String get riderDashboardTitle;

  /// Caption of the 30-day spend total on the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get riderDashboardLast30Days;

  /// Title of the 7-day spend chart on the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get riderDashboardLast7Days;

  /// Number of trips, shown on the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String riderDashboardTripCount(int count);

  /// Footnote under the 30-day spend total saying what is counted.
  ///
  /// In en, this message translates to:
  /// **'Completed rides, tips included'**
  String get riderDashboardSpendNote;

  /// Screen reader description of the rider spend chart, naming the day with the highest spend.
  ///
  /// In en, this message translates to:
  /// **'Spend over the last 7 days: {total}. Highest day: {day}, {amount}'**
  String riderDashboardChartSemantics(String total, String day, String amount);

  /// Screen reader description of the rider spend chart when no day has any spend.
  ///
  /// In en, this message translates to:
  /// **'Spend over the last 7 days: nothing spent'**
  String get riderDashboardChartEmptySemantics;

  /// Header of the most-used ride type card on the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Most used ride type'**
  String get riderDashboardTopRideType;

  /// How many of the rider's trips used the most-used ride type.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} trips'**
  String riderDashboardRideTypeShare(int count, int total);

  /// Header of the top destinations card on the rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Top destinations'**
  String get riderDashboardTopDestinations;

  /// Screen reader text for the rider dashboard loading placeholder.
  ///
  /// In en, this message translates to:
  /// **'Loading your dashboard'**
  String get riderDashboardLoadingSemantics;

  /// Title of the rider dashboard when there is no completed trip in the last 30 days.
  ///
  /// In en, this message translates to:
  /// **'No trips in the last 30 days'**
  String get riderDashboardEmptyTitle;

  /// Message of the empty rider dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your spend and favourite places show up here after your first ride.'**
  String get riderDashboardEmptyMessage;

  /// Button of the empty rider dashboard that goes back to the rider home.
  ///
  /// In en, this message translates to:
  /// **'Book a ride'**
  String get riderDashboardEmptyAction;

  /// Message of the rider dashboard when loading failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your dashboard.'**
  String get riderDashboardErrorTitle;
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
