import 'package:rydr/core/error/result.dart';

abstract interface class OnboardingRepository {
  Future<Result<void>> markOnboardingSeen();
}
