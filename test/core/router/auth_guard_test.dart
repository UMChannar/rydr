import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/router/auth_guard.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';

void main() {
  const splash = Routes.splash;
  const phone = Routes.phoneEntry;
  const otp = Routes.otpVerify;
  const home = Routes.riderHome;
  const onboarding = Routes.onboarding;
  const preview = Routes.themePreview;
  const authors = '/authors';

  // status -> location -> expected redirect (null = stay).
  final table = <AuthStatus, Map<String, String?>>{
    AuthStatus.unknown: {
      splash: null,
      phone: splash,
      otp: splash,
      home: splash,
      preview: splash,
      authors: splash,
      onboarding: null,
    },
    AuthStatus.unauthenticated: {
      splash: phone,
      phone: null,
      otp: null,
      home: phone,
      preview: phone,
      authors: phone,
      onboarding: null,
    },
    AuthStatus.authenticated: {
      splash: null,
      phone: splash,
      otp: splash,
      home: null,
      preview: null,
      authors: null,
      onboarding: null,
    },
  };

  for (final status in table.entries) {
    group('${status.key}', () {
      for (final entry in status.value.entries) {
        test('${entry.key} -> ${entry.value}', () {
          expect(
            authRedirect(location: entry.key, status: status.key),
            entry.value,
          );
        });
      }
    });
  }

  test('the bare auth prefix counts as the auth flow', () {
    expect(
      authRedirect(
        location: Routes.authPrefix,
        status: AuthStatus.unauthenticated,
      ),
      isNull,
    );
  });

  test('authGuard reads the status on every call', () {
    var status = AuthStatus.unknown;
    final guard = authGuard(() => status);

    expect(guard(home), splash);

    status = AuthStatus.authenticated;
    expect(guard(home), isNull);
  });
}
