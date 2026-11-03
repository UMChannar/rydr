import 'package:get_it/get_it.dart';
import 'package:rydr/features/rider_home/data/datasources/nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/data/datasources/simulated_nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/data/repositories/nearby_drivers_repository_impl.dart';
import 'package:rydr/features/rider_home/domain/repositories/nearby_drivers_repository.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';

void registerRiderHomeFeature(GetIt sl) {
  sl
    ..registerLazySingleton<NearbyDriversRemoteDataSource>(
      SimulatedNearbyDriversRemoteDataSource.new,
    )
    ..registerLazySingleton<NearbyDriversRepository>(
      () => NearbyDriversRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => CheckLocationAvailability(sl(), sl()))
    ..registerLazySingleton(() => RequestLocationPermission(sl(), sl()))
    ..registerLazySingleton(() => WatchCurrentPosition(sl(), sl()))
    ..registerLazySingleton(() => OpenLocationSettings(sl(), sl()))
    ..registerLazySingleton(() => WatchNearbyDrivers(sl()))
    ..registerFactory(() => LocationBloc(sl(), sl(), sl(), sl()))
    ..registerFactory(() => NearbyDriversBloc(sl()));
}
