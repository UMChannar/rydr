import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:rydr/core/config/env.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/nominatim_reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/osrm_route_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/photon_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seed_places_loader.dart';
import 'package:rydr/features/booking/data/datasources/seeded_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seeded_reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/simulated_fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/simulated_payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/simulated_route_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/sqlite_fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/sqlite_saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/repositories/fare_config_repository_impl.dart';
import 'package:rydr/features/booking/data/repositories/payment_methods_repository_impl.dart';
import 'package:rydr/features/booking/data/repositories/places_repository_impl.dart';
import 'package:rydr/features/booking/data/repositories/route_repository_impl.dart';
import 'package:rydr/features/booking/data/repositories/saved_places_repository_impl.dart';
import 'package:rydr/features/booking/domain/repositories/fare_config_repository.dart';
import 'package:rydr/features/booking/domain/repositories/payment_methods_repository.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/booking/domain/usecases/add_recent_place.dart';
import 'package:rydr/features/booking/domain/usecases/get_payment_methods.dart';
import 'package:rydr/features/booking/domain/usecases/get_ride_quote.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/domain/usecases/save_place.dart';
import 'package:rydr/features/booking/domain/usecases/search_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_recent_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_saved_places.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:uuid/uuid.dart';

/// [demoMode] picks the bundled places over the live Photon and Nominatim
/// services. Only the datasources differ; everything above them is shared.
void registerBookingFeature(GetIt sl, {required bool demoMode}) {
  sl
    ..registerLazySingleton(() => SeedPlacesLoader(rootBundle))
    ..registerLazySingleton<PlaceSearchRemoteDataSource>(
      () => demoMode
          ? SeededPlaceSearchRemoteDataSource(sl<SeedPlacesLoader>())
          : PhotonPlaceSearchRemoteDataSource(
              sl<JsonHttpClient>(),
              baseUrl: Env.photonBaseUrl,
            ),
    )
    ..registerLazySingleton<ReverseGeocodingRemoteDataSource>(
      () => demoMode
          ? SeededReverseGeocodingRemoteDataSource(sl<SeedPlacesLoader>())
          : NominatimReverseGeocodingRemoteDataSource(
              sl<JsonHttpClient>(),
              baseUrl: Env.nominatimBaseUrl,
              clock: sl<Clock>(),
            ),
    )
    ..registerLazySingleton<SavedPlacesLocalDataSource>(
      () => SqliteSavedPlacesLocalDataSource(
        sl(),
        sl(),
        sl(),
        const Uuid(),
      ),
    )
    ..registerLazySingleton<RouteRemoteDataSource>(
      () => demoMode
          ? const SimulatedRouteRemoteDataSource()
          : OsrmRouteRemoteDataSource(
              sl<JsonHttpClient>(),
              baseUrl: Env.osrmBaseUrl,
              clock: sl<Clock>(),
            ),
    )
    ..registerLazySingleton<FareConfigRemoteDataSource>(
      () => const SimulatedFareConfigRemoteDataSource(),
    )
    ..registerLazySingleton<PaymentMethodsRemoteDataSource>(
      () => const SimulatedPaymentMethodsRemoteDataSource(),
    )
    ..registerLazySingleton<FareConfigLocalDataSource>(
      () => SqliteFareConfigLocalDataSource(sl(), sl()),
    )
    ..registerLazySingleton<PlacesRepository>(
      () => PlacesRepositoryImpl(search: sl(), reverse: sl(), logger: sl()),
    )
    ..registerLazySingleton<SavedPlacesRepository>(
      () => SavedPlacesRepositoryImpl(local: sl(), logger: sl()),
    )
    ..registerLazySingleton<RouteRepository>(
      () => RouteRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<FareConfigRepository>(
      () => FareConfigRepositoryImpl(local: sl(), remote: sl(), logger: sl()),
    )
    ..registerLazySingleton<PaymentMethodsRepository>(
      () => PaymentMethodsRepositoryImpl(remote: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => const FareCalculator())
    ..registerLazySingleton(() => const PickupEtaEstimator())
    ..registerLazySingleton(
      () => GetRideQuote(
        routes: sl(),
        fareConfig: sl(),
        nearbyDrivers: sl(),
        calculator: sl(),
        etaEstimator: sl(),
        clock: sl(),
      ),
    )
    ..registerLazySingleton(() => GetRoute(sl()))
    ..registerLazySingleton(() => SearchPlaces(sl()))
    ..registerLazySingleton(() => ReverseGeocode(sl()))
    ..registerLazySingleton(() => WatchSavedPlaces(sl()))
    ..registerLazySingleton(() => SavePlace(sl()))
    ..registerLazySingleton(() => WatchRecentPlaces(sl()))
    ..registerLazySingleton(() => AddRecentPlace(sl()))
    ..registerLazySingleton(() => GetPaymentMethods(sl()))
    ..registerFactory(() => BookingBloc(sl(), sl(), sl()))
    ..registerFactory(() => RideOptionsBloc(sl()))
    ..registerFactory(() => CheckoutBloc(sl(), sl(), sl()))
    ..registerFactory(() => PlaceSearchBloc(sl()))
    ..registerFactory(() => PlaceShortcutsBloc(sl(), sl()))
    ..registerFactory(() => PickOnMapBloc(sl()));
}
