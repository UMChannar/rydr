import 'package:flutter/foundation.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/auth_guard.dart';
import 'package:rydr/core/router/go_router_refresh_stream.dart';
import 'package:rydr/core/router/onboarding_guard.dart';
import 'package:rydr/core/router/role_gate.dart';
import 'package:rydr/core/router/role_guard.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

/// Order matters: the first guard that redirects wins. Onboarding comes
/// before auth, and the role guard only sees signed-in users.
List<RouteGuard> appGuards({
  required AuthBloc authBloc,
  required UserProfileBloc profileBloc,
  required PreferencesService prefs,
}) => [
  onboardingGuard(() => prefs.onboardingSeen),
  authGuard(() => authBloc.state.status),
  roleGuard(
    () => resolveRoleGate(
      authStatus: authBloc.state.status,
      authUid: authBloc.state.user?.uid,
      profile: profileBloc.state,
    ),
  ),
];

/// Re-runs the guards when the auth status or the resolved profile changes.
Listenable appRefreshListenable({
  required AuthBloc authBloc,
  required UserProfileBloc profileBloc,
}) => Listenable.merge([
  GoRouterRefreshStream(
    authBloc.stream.map((state) => state.status).distinct(),
  ),
  GoRouterRefreshStream(
    profileBloc.stream
        .map(
          (state) => (
            state.uid,
            state.status,
            state.profile?.role,
            state.profile?.isComplete,
          ),
        )
        .distinct(),
  ),
]);
