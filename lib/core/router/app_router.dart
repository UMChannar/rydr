import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/preview/theme_preview_page.dart';
import 'package:rydr/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:rydr/features/auth/presentation/pages/phone_entry_page.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/pages/pick_on_map_page.dart';
import 'package:rydr/features/booking/presentation/pages/place_search_page.dart';
import 'package:rydr/features/booking/presentation/widgets/booking_scope.dart';
import 'package:rydr/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/role_select_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/splash_page.dart';
import 'package:rydr/features/driver/presentation/pages/driver_home_page.dart';
import 'package:rydr/features/earnings/presentation/pages/earnings_page.dart';
import 'package:rydr/features/ride_history/presentation/pages/driver_trips_page.dart';
import 'package:rydr/features/ride/presentation/pages/driver_trip_page.dart';
import 'package:rydr/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:rydr/features/ride/presentation/pages/ride_page.dart';
import 'package:rydr/features/ride_history/presentation/pages/rider_dashboard_page.dart';
import 'package:rydr/features/rider_home/presentation/pages/rider_home_page.dart';

typedef RouteGuard = String? Function(String location);

String? resolveRedirect(String location, List<RouteGuard> guards) {
  for (final guard in guards) {
    final target = guard(location);
    if (target != null && target != location) return target;
  }
  return null;
}

/// Sends a place route with an unknown `:target` back to the rider home.
String? placeTargetRedirect(GoRouterState state) =>
    PlaceTarget.tryParse(state.pathParameters[Routes.targetParam]) == null
    ? Routes.riderHome
    : null;

PlaceTarget _targetOf(GoRouterState state) =>
    PlaceTarget.tryParse(state.pathParameters[Routes.targetParam])!;

GoRouter createAppRouter({
  Listenable? refreshListenable,
  List<RouteGuard> guards = const [],
  String initialLocation = Routes.splash,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) =>
        resolveRedirect(state.matchedLocation, guards),
    routes: [
      GoRoute(
        path: Routes.splash,
        name: Routes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: Routes.onboarding,
        name: Routes.onboardingName,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: Routes.roleSelect,
        name: Routes.roleSelectName,
        builder: (context, state) => const RoleSelectPage(),
      ),
      GoRoute(
        path: Routes.profileSetup,
        name: Routes.profileSetupName,
        builder: (context, state) => const ProfileSetupPage(),
      ),
      GoRoute(
        path: Routes.phoneEntry,
        name: Routes.phoneEntryName,
        builder: (context, state) => const PhoneEntryPage(),
        routes: [
          GoRoute(
            path: Routes.otpVerifySegment,
            name: Routes.otpVerifyName,
            builder: (context, state) => const OtpVerifyPage(),
          ),
        ],
      ),
      // One shell for the whole rider area, so the home screen, search and
      // map pick share the same trip draft and saved places.
      ShellRoute(
        builder: (context, state, child) => BookingScope(child: child),
        routes: [
          GoRoute(
            path: Routes.riderHome,
            name: Routes.riderHomeName,
            builder: (context, state) => const RiderHomePage(),
            routes: [
              GoRoute(
                path: Routes.riderSearchSegment,
                name: Routes.riderSearchName,
                redirect: (context, state) => placeTargetRedirect(state),
                builder: (context, state) =>
                    PlaceSearchPage(target: _targetOf(state)),
              ),
              GoRoute(
                path: Routes.riderPickOnMapSegment,
                name: Routes.riderPickOnMapName,
                redirect: (context, state) => placeTargetRedirect(state),
                builder: (context, state) =>
                    PickOnMapPage(target: _targetOf(state)),
              ),
              GoRoute(
                path: Routes.riderRideSegment,
                name: Routes.riderRideName,
                builder: (context, state) => RidePage(
                  rideId: state.pathParameters[Routes.rideIdParam]!,
                ),
              ),
              GoRoute(
                path: Routes.riderDashboardSegment,
                name: Routes.riderDashboardName,
                builder: (context, state) => const RiderDashboardPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.driverHome,
        name: Routes.driverHomeName,
        builder: (context, state) => const DriverHomePage(),
        routes: [
          GoRoute(
            path: Routes.driverTripSegment,
            name: Routes.driverTripName,
            builder: (context, state) => DriverTripPage(
              rideId: state.pathParameters[Routes.rideIdParam]!,
            ),
          ),
          GoRoute(
            path: Routes.driverEarningsSegment,
            name: Routes.driverEarningsName,
            builder: (context, state) => const EarningsPage(),
          ),
          GoRoute(
            path: Routes.driverTripsSegment,
            name: Routes.driverTripsName,
            builder: (context, state) => const DriverTripsPage(),
          ),
        ],
      ),
      if (kDebugMode)
        GoRoute(
          path: Routes.themePreview,
          name: Routes.themePreviewName,
          builder: (context, state) => const ThemePreviewPage(),
        ),
    ],
  );
}
