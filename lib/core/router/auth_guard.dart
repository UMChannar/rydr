import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';

RouteGuard authGuard(AuthStatus Function() readStatus) =>
    (location) => authRedirect(location: location, status: readStatus());

/// Decides where the router should send the user, or null to stay put.
///
/// [location] is the matched route path (e.g. `/auth/phone`). Returning a
/// path redirects there; returning null allows the navigation.
String? authRedirect({required String location, required AuthStatus status}) {
  // The slides come before sign-in, so they are open to everyone.
  if (location == Routes.onboarding) return null;

  // `/authors` must NOT count as the auth flow, so compare the segment
  // boundary and not just a string prefix.
  final onSplash = location == Routes.splash;
  final onAuthFlow =
      location == Routes.authPrefix ||
      location.startsWith('${Routes.authPrefix}/');

  return switch (status) {
    // Session still loading: park on the splash so no screen flashes.
    AuthStatus.unknown => onSplash ? null : Routes.splash,
    AuthStatus.unauthenticated => onAuthFlow ? null : Routes.phoneEntry,
    // Landing on the right home belongs to the role guard; here the auth
    // screens just hand over to the splash.
    AuthStatus.authenticated => onAuthFlow ? Routes.splash : null,
  };
}
