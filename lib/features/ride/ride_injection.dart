import 'dart:math';

import 'package:get_it/get_it.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/ride/domain/services/driver_matcher.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride.dart';
import 'package:rydr/features/ride/domain/usecases/call_emergency.dart';
import 'package:rydr/features/ride/domain/usecases/cancel_ride.dart';
import 'package:rydr/features/ride/domain/usecases/complete_trip.dart';
import 'package:rydr/features/ride/domain/usecases/dial_phone.dart';
import 'package:rydr/features/ride/domain/usecases/expire_ride_request.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/ride/data/datasources/simulated_ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/repositories/ride_repository_impl.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/head_to_pickup.dart';
import 'package:rydr/features/ride/domain/usecases/mark_driver_arrived.dart';
import 'package:rydr/features/ride/domain/usecases/open_directions.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/usecases/share_text.dart';
import 'package:rydr/features/ride/domain/usecases/start_trip.dart';
import 'package:rydr/features/ride/domain/usecases/watch_open_ride_requests.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/data/datasources/rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/datasources/simulated_history_seeder.dart';
import 'package:rydr/features/ride/data/datasources/sqlite_rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/repositories/ride_history_repository_impl.dart';
import 'package:rydr/features/ride/domain/repositories/ride_history_repository.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';
import 'package:rydr/features/ride/domain/usecases/watch_rider_trips.dart';
import 'package:rydr/features/ride/domain/usecases/watch_trip.dart';
import 'package:uuid/uuid.dart';

void registerRideFeature(GetIt sl, {required bool demoMode}) {
  sl
    ..registerLazySingleton(() => const DriverMatcher())
    ..registerLazySingleton(() => const DriverPayoutCalculator())
    ..registerLazySingleton(
      () => SimulatedDriverDispatch(
        watchNearbyDrivers: sl(),
        matcher: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton(
      () => SimulatedTripDriver(
        goOnline: sl(),
        goOffline: sl(),
        publishLocation: sl(),
        getRoute: sl(),
        logger: sl(),
      ),
      dispose: (tripDriver) => tripDriver.dispose(),
    )
    ..registerLazySingleton<RideRemoteDataSource>(() {
      final requestFactory = SimulatedRequestFactory(
        random: Random(),
        fareCalculator: sl(),
      );
      return SimulatedRideRemoteDataSource(
        dispatch: sl(),
        tripDriver: sl(),
        clock: sl(),
        requestFactory: requestFactory,
        // Demo mode only: otherwise the history screens show real empty states.
        historySeeder: demoMode
            ? SimulatedHistorySeeder(
                factory: requestFactory,
                clock: sl(),
                random: Random(),
                newId: () => const Uuid().v4(),
              )
            : null,
      );
    })
    ..registerLazySingleton<RidesCacheLocalDataSource>(
      () => SqliteRidesCacheLocalDataSource(sl(), sl(), sl()),
    )
    ..registerLazySingleton<RideHistoryRepository>(
      () => RideHistoryRepositoryImpl(
        remote: sl(),
        local: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton(() => WatchRiderTrips(sl()))
    ..registerLazySingleton(() => WatchDriverTrips(sl()))
    ..registerLazySingleton(() => WatchTrip(sl()))
    ..registerLazySingleton<RideRepository>(
      () => RideRepositoryImpl(
        remote: sl(),
        uuid: const Uuid(),
        clock: sl(),
        logger: sl(),
      ),
    )
    ..registerLazySingleton(() => RequestRide(sl()))
    ..registerLazySingleton(() => WatchRide(sl()))
    ..registerLazySingleton(() => WatchOpenRideRequests(sl()))
    ..registerLazySingleton(() => CancelRide(sl()))
    ..registerLazySingleton(() => AcceptRide(sl()))
    ..registerLazySingleton(() => ExpireRideRequest(sl()))
    ..registerLazySingleton(() => DialPhone(sl()))
    ..registerLazySingleton(() => CallEmergency(sl()))
    ..registerLazySingleton(() => OpenDirections(sl()))
    ..registerLazySingleton(() => ShareText(sl()))
    ..registerLazySingleton(() => HeadToPickup(sl()))
    ..registerLazySingleton(() => MarkDriverArrived(sl()))
    ..registerLazySingleton(() => StartTrip(sl()))
    ..registerLazySingleton(() => CompleteTrip(sl()))
    ..registerLazySingleton(() => RateDriver(sl()))
    ..registerLazySingleton(() => RateRider(sl()))
    ..registerFactory(() => TripActionsCubit(sl(), sl(), sl(), sl()))
    ..registerFactory(() => RideBloc(sl(), sl(), sl(), sl(), sl()))
    ..registerFactory(() => DriverTrackingBloc(sl(), sl(), sl(), sl()))
    ..registerFactory(
      () => DriverTripBloc(sl(), sl(), sl(), sl(), sl(), sl()),
    );
}
