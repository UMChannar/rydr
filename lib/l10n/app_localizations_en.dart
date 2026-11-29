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
  String profileSetupStepSemantics(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get riderSetupTitle => 'Tell us about you';

  @override
  String get riderSetupSubtitle =>
      'Drivers see your first name and photo when you book.';

  @override
  String get profileNameLabel => 'FULL NAME';

  @override
  String get profileEmailLabel => 'EMAIL';

  @override
  String get profileEmailOptional => '(optional, for receipts)';

  @override
  String get profileEmailHint => 'you@example.com';

  @override
  String get profilePhoneLabel => 'PHONE';

  @override
  String get profilePhoneVerified => 'Verified';

  @override
  String get profileFinishSetup => 'Finish setup';

  @override
  String get profileAddPhoto => 'Add profile photo';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profilePhotoTake => 'Take photo';

  @override
  String get profilePhotoChoose => 'Choose from library';

  @override
  String get profilePhotoError =>
      'We couldn\'t get that photo. Please try again.';

  @override
  String driverSetupStepLabel(int current, int total) {
    return 'DRIVER SETUP · STEP $current OF $total';
  }

  @override
  String get driverSetupBack => 'Back';

  @override
  String get driverPersonalTitle => 'About you';

  @override
  String get driverPersonalSubtitle =>
      'Riders see your photo, first name and rating.';

  @override
  String get profileCnicLabel => 'CNIC NUMBER';

  @override
  String get profileCnicHint => '61101-4829173-5';

  @override
  String get profileLicenceLabel => 'DRIVING LICENCE NO.';

  @override
  String get driverDemoNotice =>
      'Demo build: details are stored as text only and are never verified.';

  @override
  String get driverNextVehicle => 'Next: your vehicle';

  @override
  String get driverVehicleTitle => 'Your vehicle';

  @override
  String get profileRideTypeLabel => 'RIDE TYPE';

  @override
  String get rideTypeBikeHint => '1 seat';

  @override
  String get rideTypeEconomyHint => '4 seats';

  @override
  String get rideTypeComfortHint => '2018+';

  @override
  String get vehicleMakeLabel => 'MAKE';

  @override
  String get vehicleModelLabel => 'MODEL';

  @override
  String vehicleColorLabel(String color) {
    return 'COLOUR · $color';
  }

  @override
  String get vehicleColorWhite => 'White';

  @override
  String get vehicleColorBlack => 'Black';

  @override
  String get vehicleColorSilver => 'Silver';

  @override
  String get vehicleColorGrey => 'Grey';

  @override
  String get vehicleColorRed => 'Red';

  @override
  String get vehicleColorBlue => 'Blue';

  @override
  String get vehiclePlateLabel => 'NUMBER PLATE';

  @override
  String get profileErrorNameRequired => 'Enter your full name.';

  @override
  String get profileErrorNameTooShort => 'Your name needs at least 2 letters.';

  @override
  String get profileErrorNameTooLong => 'Keep your name under 50 characters.';

  @override
  String get profileErrorNameInvalid =>
      'Use letters, spaces, dots, hyphens and apostrophes only.';

  @override
  String get profileErrorEmailInvalid =>
      'Enter a valid email, like you@example.com.';

  @override
  String get profileErrorCnicRequired => 'Enter your CNIC number.';

  @override
  String get profileErrorCnicInvalid =>
      'Enter all 13 digits, like 61101-4829173-5';

  @override
  String get profileErrorLicenceRequired =>
      'Enter your driving licence number.';

  @override
  String get profileErrorLicenceInvalid =>
      'Use 4 to 20 letters, digits, spaces, dashes or slashes.';

  @override
  String get vehicleErrorMakeRequired => 'Enter the vehicle make.';

  @override
  String get vehicleErrorModelRequired => 'Enter the vehicle model.';

  @override
  String get vehicleErrorTooLong => 'Use 30 characters or fewer.';

  @override
  String get vehicleErrorPlateRequired => 'Enter the number plate.';

  @override
  String get vehicleErrorPlateInvalid =>
      'Use 2 to 12 letters, digits, spaces or dashes.';

  @override
  String homeVehicleSummary(
    String color,
    String make,
    String model,
    String plate,
  ) {
    return '$color $make $model · $plate';
  }

  @override
  String homeDriverRideType(String rideType) {
    return '$rideType driver';
  }

  @override
  String get errorViewRetry => 'Try again';

  @override
  String get locationPermissionAskTitle => 'Allow location access';

  @override
  String get locationPermissionAskBody =>
      'Rydr uses your location only while the app is open to:';

  @override
  String get locationPermissionReasonPickup =>
      'Set your pickup point automatically';

  @override
  String get locationPermissionReasonDrivers => 'Show drivers near you';

  @override
  String get locationPermissionReasonTracking => 'Track your trip live';

  @override
  String get locationPermissionAllow => 'Allow while using app';

  @override
  String get locationPermissionNotNow => 'Not now';

  @override
  String get locationPermissionBlockedTitle => 'Location is turned off';

  @override
  String get locationPermissionBlockedBody =>
      'Without it you\'ll need to type your pickup every time. You can turn it on in Settings → Rydr → Location.';

  @override
  String get locationPermissionOpenSettings => 'Open Settings';

  @override
  String get locationServicesOffTitle => 'Location services are off';

  @override
  String get locationServicesOffBody =>
      'Turn on location services on your device so Rydr can find your pickup point, or enter it manually.';

  @override
  String get locationServicesOpenSettings => 'Open location settings';

  @override
  String get locationPermissionEnterManually => 'Enter pickup manually';

  @override
  String get locationErrorMessage =>
      'We couldn\'t get your location. Please try again.';

  @override
  String get locationSettingsOpenFailed =>
      'We couldn\'t open Settings. Please open it yourself and turn on location for Rydr.';

  @override
  String riderHomeGreeting(String period, String name) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'morning': 'Good morning, $name',
        'afternoon': 'Good afternoon, $name',
        'other': 'Good evening, $name',
      },
    );
    return '$_temp0';
  }

  @override
  String riderHomeGreetingNoName(String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'morning': 'Good morning',
        'afternoon': 'Good afternoon',
        'other': 'Good evening',
      },
    );
    return '$_temp0';
  }

  @override
  String get riderHomeWhereTo => 'Where to?';

  @override
  String get riderHomeSearchHint => 'Search destination';

  @override
  String get riderHomePickOnMap => 'Map';

  @override
  String riderHomeDriversNearby(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drivers nearby',
      one: '1 driver nearby',
    );
    return '$_temp0';
  }

  @override
  String get riderHomeFindingDrivers => 'Finding drivers…';

  @override
  String get riderHomeNoDrivers => 'No drivers nearby';

  @override
  String get riderHomeDriversUnavailable => 'Drivers unavailable · Retry';

  @override
  String get riderHomeFindingLocation => 'Finding your location…';

  @override
  String get riderHomeLocationOff => 'Location off · Turn on';

  @override
  String get riderHomeMenuTooltip => 'Menu';

  @override
  String get riderHomeProfileTooltip => 'Profile';

  @override
  String get riderHomeRecenterTooltip => 'Recenter on my location';

  @override
  String get riderHomeLoadingSemantics => 'Loading';

  @override
  String get riderMenuSignOut => 'Sign out';

  @override
  String get riderMenuThemePreview => 'Theme preview';

  @override
  String get mapAttributionOsm => 'OpenStreetMap contributors';

  @override
  String get mapAttributionCarto => 'CARTO';

  @override
  String get placeSearchBack => 'Back';

  @override
  String get placeSearchPickupLabel => 'Pickup';

  @override
  String get placeSearchPickupHint => 'Search pickup';

  @override
  String get placeSearchDropoffLabel => 'Drop-off';

  @override
  String get placeSearchDropoffHint => 'Search destination';

  @override
  String get placeSearchHomeHint => 'Search for your home';

  @override
  String get placeSearchWorkHint => 'Search for your work';

  @override
  String get placeSearchCurrentLocation => 'Current location';

  @override
  String get placeSearchUseCurrentLocation => 'Use current location';

  @override
  String get placeSearchClear => 'Clear';

  @override
  String get placeSearchChooseOnMap => 'Choose on map';

  @override
  String get placeSearchResultsHeader => 'Results';

  @override
  String get placeSearchRecentHeader => 'Recent';

  @override
  String get placeSearchEmptyTitle => 'No places found';

  @override
  String get placeSearchEmptyBody =>
      'Check the spelling or try a nearby landmark.';

  @override
  String get placeSearchLoadingSemantics => 'Searching for places';

  @override
  String get savedPlaceHome => 'Home';

  @override
  String get savedPlaceWork => 'Work';

  @override
  String get savedPlaceNotSet => 'Tap to set';

  @override
  String get savedPlaceChangeHint => 'Hold to change';

  @override
  String distanceMeters(String amount) {
    return '$amount m';
  }

  @override
  String distanceKilometers(String amount) {
    return '$amount km';
  }

  @override
  String get pickOnMapLabelPickup => 'Pickup';

  @override
  String get pickOnMapLabelDropoff => 'Drop-off';

  @override
  String get pickOnMapConfirmPickup => 'Confirm pickup';

  @override
  String get pickOnMapConfirmDropoff => 'Confirm drop-off';

  @override
  String get pickOnMapSetHome => 'Set as Home';

  @override
  String get pickOnMapSetWork => 'Set as Work';

  @override
  String get pickOnMapMoving => 'Move the map to place the pin';

  @override
  String get pickOnMapFinding => 'Finding address…';

  @override
  String get pickOnMapAddressUnavailable => 'Address unavailable';

  @override
  String get pickOnMapPinnedLocation => 'Pinned location';

  @override
  String pickOnMapDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String get tripSummaryChoosePickup => 'Choose pickup';

  @override
  String get tripSummaryFindingAddress => 'Finding address…';

  @override
  String get tripSummaryAddressUnavailable => 'Address unavailable';

  @override
  String get tripSummaryClear => 'Clear trip';

  @override
  String get tripSummaryEditPickup => 'Change pickup';

  @override
  String get tripSummaryEditDropoff => 'Change drop-off';

  @override
  String get rideOptionsTitle => 'Choose a ride';

  @override
  String rideOptionsArriveBy(String time) {
    return 'Arrive by $time';
  }

  @override
  String rideOptionsRouteStats(String distance, String duration) {
    return '$distance · $duration';
  }

  @override
  String tripDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String tripDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String rideOptionSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String rideOptionEtaAway(int minutes) {
    return '$minutes min away';
  }

  @override
  String get rideOptionNoDrivers => 'No drivers nearby';

  @override
  String get rideOptionBikeTagline => 'fastest';

  @override
  String get rideOptionComfortTagline => 'newer cars';

  @override
  String rideOptionDetail(String eta, String tagline) {
    return '$eta · $tagline';
  }

  @override
  String rideOptionsConfirm(String rideType, String fare) {
    return 'Confirm $rideType · $fare';
  }

  @override
  String get rideOptionsConfirmIdle => 'Confirm ride';

  @override
  String get rideScreenTitle => 'Your ride';

  @override
  String get rideLoadingSemantics => 'Loading your ride';

  @override
  String get rideNotFoundTitle => 'Ride not found';

  @override
  String get rideNotFoundMessage => 'This ride is no longer available.';

  @override
  String get rideBackToHome => 'Back to home';

  @override
  String paymentMethodSavedCard(String brand, String last4) {
    return '$brand •••• $last4';
  }

  @override
  String get tripSheetExpand => 'Show trip details and all rides';

  @override
  String get tripSheetCollapse => 'Collapse trip details';

  @override
  String get rideOptionsNoRoute =>
      'We couldn\'t find a route for this trip. Try a different pickup or drop-off.';

  @override
  String get rideOptionsTooClose =>
      'Pickup and drop-off are too close for a ride. Choose a drop-off farther away.';

  @override
  String get rideOptionsNeedPickup => 'Choose a pickup to see ride options.';

  @override
  String get rideOptionsLoadingSemantics => 'Loading ride options';

  @override
  String paymentMethodRowSemantics(String method) {
    return 'Payment method, $method';
  }

  @override
  String get paymentMethodChangeHint => 'change payment method';

  @override
  String get paymentMethodSheetTitle => 'Payment';

  @override
  String get paymentMethodCashDetail => 'Pay the driver at drop-off';

  @override
  String get paymentMethodCardDetail => 'Demo card · no real charge';

  @override
  String get paymentMethodSheetDone => 'Done';

  @override
  String get paymentMethodsLoadingSemantics => 'Loading payment methods';

  @override
  String fareAmount(int amount) {
    final intl.NumberFormat amountNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String amountString = amountNumberFormat.format(amount);

    return 'Rs $amountString';
  }

  @override
  String get rideSearchingTitle => 'Finding your driver';

  @override
  String rideSearchingMessage(String rideType) {
    return 'Matching you with the nearest $rideType …';
  }

  @override
  String get rideCancelRequest => 'Cancel request';

  @override
  String get rideCancelTitle => 'Cancel this ride?';

  @override
  String get rideCancelSubtitle => 'Tell us why. It helps us match you better.';

  @override
  String get rideCancelNoFee => 'No fee. Your driver hasn\'t arrived yet.';

  @override
  String rideCancelFee(String fee) {
    return 'A cancellation fee of $fee applies because your driver has arrived.';
  }

  @override
  String get rideCancelReasonSlow => 'Driver is taking too long';

  @override
  String get rideCancelReasonPlans => 'My plans changed';

  @override
  String get rideCancelReasonMistake => 'Booked by mistake';

  @override
  String get rideCancelReasonPickup => 'Wrong pickup location';

  @override
  String get rideCancelReasonOther => 'Other';

  @override
  String get rideKeepRide => 'Keep my ride';

  @override
  String get rideCancelConfirm => 'Cancel ride';

  @override
  String get rideCancelled => 'Ride cancelled';

  @override
  String get rideBannerOnTheWayTitle => 'Driver is on the way';

  @override
  String rideBannerMeetAt(String pickup) {
    return 'Meet at $pickup';
  }

  @override
  String rideBannerArrivedTitle(String name) {
    return '$name has arrived';
  }

  @override
  String get rideBannerArrivedFallback => 'Your driver has arrived';

  @override
  String rideBannerLookFor(String colour, String model) {
    return 'Look for a $colour $model';
  }

  @override
  String get rideMatchPlate => 'Match this plate';

  @override
  String get rideFreeWaiting => 'Free waiting time';

  @override
  String get rideFreeWaitingOver => 'Free waiting time is over';

  @override
  String rideCancelWithFee(String fee) {
    return 'Cancel ride · $fee fee applies';
  }

  @override
  String get rideEtaMinutesUnit => 'min';

  @override
  String rideEtaSemantics(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Arriving in $minutes minutes',
      one: 'Arriving in 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get rideDriverFallbackName => 'Your driver';

  @override
  String rideDriverRatingSemantics(String rating) {
    return 'Rated $rating out of 5';
  }

  @override
  String rideVehicleLine(String make, String model, String colour) {
    return '$make $model · $colour';
  }

  @override
  String ridePlateSemantics(String plate) {
    return 'Number plate $plate';
  }

  @override
  String get rideDriverLoadingSemantics => 'Loading driver details';

  @override
  String get rideRecenterTooltip => 'Recenter map';

  @override
  String get rideLocationUnavailable => 'Live location unavailable';

  @override
  String get rideCancelTrip => 'Cancel ride';

  @override
  String get rideNoDriverTitle => 'No drivers available';

  @override
  String rideNoDriverMessage(String rideType) {
    return 'All nearby $rideType drivers are busy right now. You weren\'t charged.';
  }

  @override
  String get rideStatusPlaceholder => 'Your trip is updating.';

  @override
  String get driverMenuTooltip => 'Menu';

  @override
  String get driverTodayLabel => 'TODAY';

  @override
  String get driverStatUnavailable => '—';

  @override
  String get driverStatUnavailableSemantics => 'Not available yet';

  @override
  String get driverStatTrips => 'Trips';

  @override
  String get driverStatOnline => 'Online';

  @override
  String get driverStatRating => 'Rating';

  @override
  String onlineDurationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String onlineDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String get driverStatusOnlineTitle => 'You\'re online';

  @override
  String get driverStatusOfflineTitle => 'You\'re offline';

  @override
  String get driverStatusGoingOnline => 'Going online…';

  @override
  String get driverStatusGoingOffline => 'Going offline…';

  @override
  String get driverStatusOnlineSubtitle => 'Looking for trips nearby';

  @override
  String get driverStatusOfflineSubtitle =>
      'Go online to start receiving trips';

  @override
  String get driverStatusTripAccepted => 'Trip accepted';

  @override
  String incomingRequestTitle(String rideType) {
    return 'New request · $rideType';
  }

  @override
  String incomingRequestTripSummary(
    String payment,
    String distance,
    String duration,
  ) {
    return '$payment · $distance · $duration trip';
  }

  @override
  String incomingRequestPickupLabel(String distance) {
    return 'Pickup · $distance away';
  }

  @override
  String get incomingRequestDropoffLabel => 'Drop-off';

  @override
  String incomingRequestCountdownSemantics(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds left to respond',
      one: '1 second left to respond',
    );
    return '$_temp0';
  }

  @override
  String incomingRequestAnnouncement(String rideType, String fare) {
    return 'New $rideType request, $fare';
  }

  @override
  String get incomingRequestAccept => 'Accept ride';

  @override
  String get incomingRequestDecline => 'Decline';

  @override
  String get incomingRequestUnavailable =>
      'That request is no longer available.';

  @override
  String get incomingRequestTimedOut =>
      'Request declined because time ran out.';

  @override
  String get driverGoOnline => 'Go online';

  @override
  String get driverGoOffline => 'Go offline';

  @override
  String get driverLocationDenied =>
      'Allow location to go online and receive trips.';

  @override
  String get driverLocationServicesOff =>
      'Turn on your device location to go online.';

  @override
  String get driverLocationSettingsAction => 'Settings';

  @override
  String get rideBannerTripTitle => 'Trip in progress';

  @override
  String get rideBannerCompletedTitle => 'Trip completed';

  @override
  String rideArrivingAt(String place) {
    return 'Arriving at $place';
  }

  @override
  String rideArrivalTime(String time) {
    return 'ETA $time';
  }

  @override
  String rideTripProgressSemantics(int percent) {
    return '$percent% of the trip done';
  }

  @override
  String get rideCompletedTitle => 'You\'ve arrived';

  @override
  String rideCompletedPayCash(String fare) {
    return 'Pay $fare in cash to your driver';
  }

  @override
  String rideCompletedPaidCard(String fare) {
    return '$fare charged to your card';
  }

  @override
  String get rideDone => 'Done';

  @override
  String get rideCall => 'Call';

  @override
  String get rideMessage => 'Message';

  @override
  String get rideShareTrip => 'Share trip';

  @override
  String get rideShareLiveTrip => 'Share live trip';

  @override
  String get rideSos => 'SOS';

  @override
  String rideSosTooltip(String number) {
    return 'Call emergency services ($number)';
  }

  @override
  String get rideChatComingSoon => 'Chat is coming in the next update';

  @override
  String get rideCallUnavailable => 'Phone number unavailable';

  @override
  String rideShareMessage(
    String driver,
    String vehicle,
    String plate,
    String pickup,
    String dropoff,
  ) {
    return 'I\'m on a Rydr trip with $driver in a $vehicle ($plate) from $pickup to $dropoff.';
  }

  @override
  String rideShareMessageNoDriver(String pickup, String dropoff) {
    return 'I\'m on a Rydr trip from $pickup to $dropoff.';
  }

  @override
  String get rideCallFailed => 'Couldn\'t open the phone app';

  @override
  String get rideShareFailed => 'Couldn\'t open sharing';

  @override
  String get rideDirectionsFailed => 'Couldn\'t open maps';

  @override
  String get driverTripHeading => 'Heading to pickup';

  @override
  String get driverTripAtPickup => 'At pickup · waiting for rider';

  @override
  String get driverTripOnTrip => 'On trip';

  @override
  String get driverTripPickingUp => 'Picking up';

  @override
  String driverTripEtaDistance(String eta, String distance) {
    return '$eta · $distance';
  }

  @override
  String get driverTripOpenInMaps => 'Open in Google Maps';

  @override
  String get driverTripArrived => 'I\'ve arrived';

  @override
  String get driverTripRetry => 'Retry';

  @override
  String get driverTripConfirmRider => 'Confirm the rider before starting';

  @override
  String get driverTripSlideToStart => 'Slide to start trip';

  @override
  String get driverTripDroppingOff => 'Dropping off';

  @override
  String get driverTripFare => 'Fare';

  @override
  String get driverTripElapsed => 'Elapsed';

  @override
  String get driverTripRideType => 'Ride type';

  @override
  String driverTripFareMethod(String fare, String method) {
    return '$fare · $method';
  }

  @override
  String get driverTripComplete => 'Complete trip';

  @override
  String get driverTripRiderCancelled => 'The rider cancelled this trip';

  @override
  String get driverTripDone => 'Done';

  @override
  String collectCashCompleted(String place) {
    return 'Trip completed · $place';
  }

  @override
  String get collectCashFrom => 'Collect from rider';

  @override
  String collectCashTripStats(String distance, String duration, String type) {
    return '$distance · $duration · $type';
  }

  @override
  String get collectCashTripFare => 'Trip fare';

  @override
  String collectCashCommission(int percent) {
    return 'Rydr commission (demo $percent%)';
  }

  @override
  String collectCashCommissionAmount(String amount) {
    return '−$amount';
  }

  @override
  String get collectCashYouEarn => 'You earn';

  @override
  String get collectCashReceived => 'Cash received';

  @override
  String get collectCashPaidByCard => 'Paid by card';

  @override
  String get menuEarnings => 'Earnings';

  @override
  String get menuTripHistory => 'Trip history';

  @override
  String get earningsTitle => 'Earnings';

  @override
  String get earningsToday => 'Today';

  @override
  String get earningsLast7Days => 'Last 7 days';

  @override
  String earningsHeroToday(String date) {
    return 'Today, $date';
  }

  @override
  String earningsHeroRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String earningsHeroNote(int percent) {
    return 'After the $percent% Rydr fee, tips included';
  }

  @override
  String earningsChartSemantics(String day, String amount) {
    return 'Earnings for the last 7 days. Best day: $day, $amount';
  }

  @override
  String get earningsChartSemanticsNone =>
      'Earnings for the last 7 days. No earnings yet';

  @override
  String get earningsStatTrips => 'Trips';

  @override
  String get earningsStatOnline => 'Online';

  @override
  String get earningsStatAvgFare => 'Avg fare';

  @override
  String get earningsRecentTrips => 'Recent trips';

  @override
  String get earningsSeeAll => 'See all';

  @override
  String get earningsEmptyTitle => 'No earnings yet';

  @override
  String get earningsEmptyMessage =>
      'Complete a trip and your earnings will show up here.';

  @override
  String get earningsEmptyAction => 'Go online';

  @override
  String get earningsErrorTitle => 'We couldn\'t load your earnings.';

  @override
  String get earningsLoadingSemantics => 'Loading earnings';

  @override
  String get driverTripsTitle => 'Trip history';

  @override
  String get tripFilterAll => 'All';

  @override
  String get tripFilterCompleted => 'Completed';

  @override
  String get tripFilterCancelled => 'Cancelled';

  @override
  String get driverTripsToday => 'Today';

  @override
  String get driverTripsYesterday => 'Yesterday';

  @override
  String driverTripsDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String driverTripRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String driverTripMeta(String time, String distance) {
    return '$time · $distance';
  }

  @override
  String driverTripMetaRated(String time, String distance, int stars) {
    return '$time · $distance · ★ $stars';
  }

  @override
  String get driverTripRowRiderCancelled => 'Rider cancelled';

  @override
  String get driverTripRowYouCancelled => 'You cancelled';

  @override
  String get paymentNone => '—';

  @override
  String get driverTripsEmptyTitle => 'No trips here';

  @override
  String get driverTripsEmptyMessage =>
      'Trips you complete or cancel will show up here.';

  @override
  String get driverTripsErrorTitle => 'We couldn\'t load your trips.';

  @override
  String get driverTripsLoadingSemantics => 'Loading trips';

  @override
  String get driverEarningsPillTooltip => 'Open earnings';

  @override
  String get menuRiderDashboard => 'Your dashboard';

  @override
  String get riderDashboardTitle => 'Your dashboard';

  @override
  String get riderDashboardLast30Days => 'Last 30 days';

  @override
  String get riderDashboardLast7Days => 'Last 7 days';

  @override
  String riderDashboardTripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String get riderDashboardSpendNote => 'Completed rides, tips included';

  @override
  String riderDashboardChartSemantics(String total, String day, String amount) {
    return 'Spend over the last 7 days: $total. Highest day: $day, $amount';
  }

  @override
  String get riderDashboardChartEmptySemantics =>
      'Spend over the last 7 days: nothing spent';

  @override
  String get riderDashboardTopRideType => 'Most used ride type';

  @override
  String riderDashboardRideTypeShare(int count, int total) {
    return '$count of $total trips';
  }

  @override
  String get riderDashboardTopDestinations => 'Top destinations';

  @override
  String get riderDashboardLoadingSemantics => 'Loading your dashboard';

  @override
  String get riderDashboardEmptyTitle => 'No trips in the last 30 days';

  @override
  String get riderDashboardEmptyMessage =>
      'Your spend and favourite places show up here after your first ride.';

  @override
  String get riderDashboardEmptyAction => 'Book a ride';

  @override
  String get riderDashboardErrorTitle => 'We couldn\'t load your dashboard.';
}
