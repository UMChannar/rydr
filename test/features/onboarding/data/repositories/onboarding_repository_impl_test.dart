import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/onboarding/data/repositories/onboarding_repository_impl.dart';

class _MockPreferences extends Mock implements PreferencesService {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockPreferences preferences;
  late OnboardingRepositoryImpl repository;

  setUp(() {
    preferences = _MockPreferences();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = OnboardingRepositoryImpl(
      preferences: preferences,
      logger: logger,
    );
  });

  test('stores onboardingSeen = true', () async {
    when(() => preferences.setOnboardingSeen(true)).thenAnswer((_) async {});

    final result = await repository.markOnboardingSeen();

    expect(result, isA<Ok<void>>());
    verify(() => preferences.setOnboardingSeen(true)).called(1);
  });

  test('a storage error becomes a failure', () async {
    when(
      () => preferences.setOnboardingSeen(true),
    ).thenThrow(PlatformException(code: 'x'));

    final result = await repository.markOnboardingSeen();

    expect((result as Err).failure, isA<UnexpectedFailure>());
  });
}
