import 'package:get_it/get_it.dart';
import 'package:rydr/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:rydr/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rydr/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';

void registerOnboardingFeature(GetIt sl) {
  sl
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(preferences: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => CompleteOnboarding(sl()))
    ..registerFactory(() => OnboardingCubit(completeOnboarding: sl()))
    ..registerFactory(() => RoleSelectCubit(setUserRole: sl()));
}
