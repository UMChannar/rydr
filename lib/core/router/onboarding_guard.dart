import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';

RouteGuard onboardingGuard(bool Function() readSeen) =>
    (location) => onboardingRedirect(location: location, seen: readSeen());

/// First launch sends everything to the slides; once seen, the slides send
/// back to the splash, which the other guards then route on.
String? onboardingRedirect({required String location, required bool seen}) {
  final onOnboarding = location == Routes.onboarding;
  if (!seen) return onOnboarding ? null : Routes.onboarding;
  return onOnboarding ? Routes.splash : null;
}
