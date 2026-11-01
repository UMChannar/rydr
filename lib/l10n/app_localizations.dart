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
