abstract final class Routes {
  static const splash = '/';
  static const splashName = 'splash';

  static const onboarding = '/onboarding';
  static const onboardingName = 'onboarding';

  static const roleSelect = '/role';
  static const roleSelectName = 'roleSelect';

  static const profileSetup = '/profile/setup';
  static const profileSetupName = 'profileSetup';

  static const authPrefix = '/auth';
  static const phoneEntry = '/auth/phone';
  static const phoneEntryName = 'phoneEntry';
  static const otpVerifySegment = 'verify';
  static const otpVerify = '/auth/phone/verify';
  static const otpVerifyName = 'otpVerify';

  /// TEMPORARY: replaced by the rider shell in a later branch.
  static const riderHome = '/rider';
  static const riderHomeName = 'riderHome';

  /// `:target` is a `PlaceTarget` path segment (pickup, dropoff, home, work).
  static const targetParam = 'target';
  static const riderSearchSegment = 'search/:$targetParam';
  static const riderSearchName = 'riderSearch';
  static String riderSearch(String target) => '/rider/search/$target';
  static const riderPickOnMapSegment = 'pick-on-map/:$targetParam';
  static const riderPickOnMapName = 'riderPickOnMap';
  static String riderPickOnMap(String target) => '/rider/pick-on-map/$target';

  static const rideIdParam = 'rideId';
  static const riderRideSegment = 'ride/:$rideIdParam';
  static const riderRideName = 'riderRide';
  static String riderRide(String rideId) => '/rider/ride/$rideId';

  static const riderDashboardSegment = 'dashboard';
  static const riderDashboard = '/rider/dashboard';
  static const riderDashboardName = 'riderDashboard';

  static const driverHome = '/driver';
  static const driverHomeName = 'driverHome';

  static const driverTripSegment = 'trip/:$rideIdParam';
  static const driverTripName = 'driverTrip';
  static String driverTrip(String rideId) => '/driver/trip/$rideId';

  static const driverEarningsSegment = 'earnings';
  static const driverEarningsName = 'driverEarnings';
  static const driverEarnings = '/driver/earnings';

  static const driverTripsSegment = 'trips';
  static const driverTripsName = 'driverTrips';
  static const driverTrips = '/driver/trips';

  static const themePreview = '/dev/theme-preview';
  static const themePreviewName = 'themePreview';
}
