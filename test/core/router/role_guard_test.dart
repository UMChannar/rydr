import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/router/role_gate.dart';
import 'package:rydr/core/router/role_guard.dart';
import 'package:rydr/core/router/routes.dart';

void main() {
  const splash = Routes.splash;
  const role = Routes.roleSelect;
  const profile = Routes.profileSetup;
  const rider = Routes.riderHome;
  const riderDeep = '/rider/trips';
  const driver = Routes.driverHome;
  const driverDeep = '/driver/earnings';
  final driverTrip = Routes.driverTrip('ride-1');

  // Locations the role guard never touches.
  const outside = [
    Routes.phoneEntry,
    Routes.otpVerify,
    Routes.themePreview,
    Routes.onboarding,
    '/authors',
    '/riders',
    '/roles',
    '/profiles',
    '/profile',
    '/drivers',
  ];

  // gate -> location (inside the signed-in area) -> expected redirect.
  final table = <RoleGate, Map<String, String?>>{
    RoleGate.signedOut: {
      splash: null,
      role: null,
      profile: null,
      rider: null,
      riderDeep: null,
      driver: null,
      driverDeep: null,
      driverTrip: null,
    },
    RoleGate.unknown: {
      splash: null,
      role: splash,
      profile: splash,
      rider: splash,
      riderDeep: splash,
      driver: splash,
      driverDeep: splash,
      driverTrip: splash,
    },
    RoleGate.needsRole: {
      splash: role,
      role: null,
      profile: role,
      rider: role,
      riderDeep: role,
      driver: role,
      driverDeep: role,
      driverTrip: role,
    },
    RoleGate.needsProfile: {
      splash: profile,
      role: profile,
      profile: null,
      rider: profile,
      riderDeep: profile,
      driver: profile,
      driverDeep: profile,
      driverTrip: profile,
    },
    RoleGate.rider: {
      splash: rider,
      role: rider,
      profile: rider,
      rider: null,
      riderDeep: null,
      driver: rider,
      driverDeep: rider,
      driverTrip: rider,
    },
    RoleGate.driver: {
      splash: driver,
      role: driver,
      profile: driver,
      rider: driver,
      riderDeep: driver,
      driver: null,
      driverDeep: null,
      driverTrip: null,
    },
  };

  for (final gate in table.entries) {
    group('${gate.key}', () {
      for (final entry in gate.value.entries) {
        test('${entry.key} -> ${entry.value}', () {
          expect(
            roleRedirect(location: entry.key, gate: gate.key),
            entry.value,
          );
        });
      }

      for (final location in outside) {
        test('$location is left alone', () {
          expect(roleRedirect(location: location, gate: gate.key), isNull);
        });
      }
    });
  }

  test('roleGuard reads the gate on every call', () {
    var gate = RoleGate.unknown;
    final guard = roleGuard(() => gate);

    expect(guard(rider), splash);

    gate = RoleGate.rider;
    expect(guard(rider), isNull);
  });
}
