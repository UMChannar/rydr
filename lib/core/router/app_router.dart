import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/preview/theme_preview_page.dart';
import 'package:rydr/features/auth/presentation/pages/home_placeholder_page.dart';
import 'package:rydr/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:rydr/features/auth/presentation/pages/phone_entry_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/role_select_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/splash_page.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:rydr/features/rider_home/presentation/pages/rider_home_page.dart';

typedef RouteGuard = String? Function(String location);

String? resolveRedirect(String location, List<RouteGuard> guards) {
  for (final guard in guards) {
    final target = guard(location);
    if (target != null && target != location) return target;
  }
  return null;
}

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
      GoRoute(
        path: Routes.riderHome,
        name: Routes.riderHomeName,
        builder: (context, state) => const RiderHomePage(),
      ),
      GoRoute(
        path: Routes.driverHome,
        name: Routes.driverHomeName,
        builder: (context, state) =>
            const HomePlaceholderPage(role: UserRole.driver),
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
