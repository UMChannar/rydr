import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/role_gate.dart';
import 'package:rydr/core/router/routes.dart';

RouteGuard roleGuard(RoleGate Function() readGate) =>
    (location) => roleRedirect(location: location, gate: readGate());

/// Decides where a signed-in user belongs, or null to stay put.
///
/// Only acts inside the signed-in area (`/`, `/role`, `/profile/setup`,
/// `/rider...`, `/driver...`); every other location, such as the auth screens or the dev
/// pages, is left to the other guards. Returning a path redirects there;
/// returning null allows the navigation.
String? roleRedirect({required String location, required RoleGate gate}) {
  // Compare the segment boundary, so `/riders` is not the rider area.
  bool within(String root) => location == root || location.startsWith('$root/');

  final onSplash = location == Routes.splash;
  final onRoleSelect = within(Routes.roleSelect);
  final onProfileSetup = within(Routes.profileSetup);
  final onRider = within(Routes.riderHome);
  final onDriver = within(Routes.driverHome);

  if (!onSplash && !onRoleSelect && !onProfileSetup && !onRider && !onDriver) {
    return null;
  }

  return switch (gate) {
    // The auth guard owns signed-out users.
    RoleGate.signedOut => null,
    // Profile still loading (or failed): park on the splash, never role select.
    RoleGate.unknown => onSplash ? null : Routes.splash,
    RoleGate.needsRole => onRoleSelect ? null : Routes.roleSelect,
    RoleGate.needsProfile => onProfileSetup ? null : Routes.profileSetup,
    RoleGate.rider => onRider ? null : Routes.riderHome,
    RoleGate.driver => onDriver ? null : Routes.driverHome,
  };
}
