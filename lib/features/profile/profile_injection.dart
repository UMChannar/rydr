import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rydr/core/config/env.dart';
import 'package:rydr/features/profile/data/datasources/driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/data/datasources/simulated_driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/data/datasources/simulated_user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/repositories/driver_directory_repository_impl.dart';
import 'package:rydr/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:rydr/features/profile/domain/repositories/driver_directory_repository.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/profile/domain/usecases/pick_profile_photo.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/watch_user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

void registerProfileFeature(GetIt sl) {
  sl
    ..registerLazySingleton<UserProfileRemoteDataSource>(
      () => SimulatedUserProfileRemoteDataSource(
        secureStorage: sl(),
        documentsPath: () async =>
            (await getApplicationDocumentsDirectory()).path,
      ),
    )
    ..registerLazySingleton<UserProfileRepository>(
      () => UserProfileRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<DriverDirectoryRemoteDataSource>(
      () => SimulatedDriverDirectoryRemoteDataSource(
        phone: Env.demoDriverPhone.trim().isEmpty
            ? null
            : Env.demoDriverPhone.trim(),
      ),
    )
    ..registerLazySingleton<DriverDirectoryRepository>(
      () => DriverDirectoryRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => GetDriverProfile(sl()))
    ..registerLazySingleton(() => WatchUserProfile(sl()))
    ..registerLazySingleton(() => SetUserRole(sl()))
    ..registerLazySingleton(() => const ProfileValidator())
    ..registerLazySingleton(() => SaveUserProfile(sl(), sl()))
    ..registerLazySingleton(() => PickProfilePhoto(sl(), sl()))
    ..registerFactory(() => ProfileFormBloc(sl(), sl(), sl()))
    ..registerLazySingleton<UserProfileBloc>(
      () => UserProfileBloc(watchAuthState: sl(), watchUserProfile: sl()),
      dispose: (bloc) => bloc.close(),
    );
}
