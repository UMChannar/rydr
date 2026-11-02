import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/router/onboarding_guard.dart';
import 'package:rydr/core/router/routes.dart';

void main() {
  const onboarding = Routes.onboarding;

  group('not seen', () {
    for (final location in [
      Routes.splash,
      Routes.phoneEntry,
      Routes.otpVerify,
      Routes.roleSelect,
      Routes.themePreview,
    ]) {
      test('$location -> onboarding', () {
        expect(onboardingRedirect(location: location, seen: false), onboarding);
      });
    }

    test('onboarding stays', () {
      expect(onboardingRedirect(location: onboarding, seen: false), isNull);
    });
  });

  group('seen', () {
    test('onboarding -> splash', () {
      expect(
        onboardingRedirect(location: onboarding, seen: true),
        Routes.splash,
      );
    });

    for (final location in [
      Routes.splash,
      Routes.phoneEntry,
      Routes.roleSelect,
      Routes.themePreview,
    ]) {
      test('$location stays', () {
        expect(onboardingRedirect(location: location, seen: true), isNull);
      });
    }
  });

  test('onboardingGuard reads the flag on every call', () {
    var seen = false;
    final guard = onboardingGuard(() => seen);

    expect(guard(Routes.splash), onboarding);

    seen = true;
    expect(guard(Routes.splash), isNull);
  });
}
