import 'package:get_it/get_it.dart';
import 'package:rydr/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/datasources/simulated_driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/datasources/simulated_session_seeder.dart';
import 'package:rydr/features/driver/data/repositories/driver_availability_repository_impl.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/domain/services/location_publish_throttle.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';

void registerDriverFeature(GetIt sl, {required bool demoMode}) {
  sl
    ..registerLazySingleton<DriverRemoteDataSource>(
      () => SimulatedDriverRemoteDataSource(
        clock: sl(),
        sessionSeeder: demoMode
            ? SimulatedSessionSeeder(clock: sl()).call
            : null,
      ),
    )
    ..registerLazySingleton<DriverAvailabilityRepository>(
      () => DriverAvailabilityRepositoryImpl(
        remote: sl(),
        clock: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton(() => GoOnline(sl()))
    ..registerLazySingleton(() => PublishDriverLocation(sl()))
    ..registerLazySingleton(() => GoOffline(sl()))
    ..registerLazySingleton(() => WatchDriverLocation(sl()))
    ..registerLazySingleton(() => WatchOnlineSessions(sl()))
    ..registerLazySingleton(() => const LocationPublishThrottle())
    ..registerFactory(
      () => DriverAvailabilityBloc(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    ..registerFactory(() => IncomingRequestBloc(sl(), sl(), sl()));
}
