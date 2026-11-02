import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl({
    required this._preferences,
    required this._logger,
  });

  final PreferencesService _preferences;
  final AppLogger _logger;

  @override
  Future<Result<void>> markOnboardingSeen() =>
      guard(() => _preferences.setOnboardingSeen(true), logger: _logger);
}
