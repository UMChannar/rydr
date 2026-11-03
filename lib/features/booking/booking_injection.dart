import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:rydr/core/config/env.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/nominatim_reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/photon_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seed_places_loader.dart';
import 'package:rydr/features/booking/data/datasources/seeded_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seeded_reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/sqlite_saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/repositories/places_repository_impl.dart';
import 'package:rydr/features/booking/data/repositories/saved_places_repository_impl.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';
import 'package:rydr/features/booking/domain/usecases/add_recent_place.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/domain/usecases/save_place.dart';
import 'package:rydr/features/booking/domain/usecases/search_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_recent_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_saved_places.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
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
    ..registerLazySingleton<PlacesRepository>(
      () => PlacesRepositoryImpl(search: sl(), reverse: sl(), logger: sl()),
    )
    ..registerLazySingleton<SavedPlacesRepository>(
      () => SavedPlacesRepositoryImpl(local: sl(), logger: sl()),
    )
    ..registerLazySingleton(() => SearchPlaces(sl()))
    ..registerLazySingleton(() => ReverseGeocode(sl()))
    ..registerLazySingleton(() => WatchSavedPlaces(sl()))
    ..registerLazySingleton(() => SavePlace(sl()))
    ..registerLazySingleton(() => WatchRecentPlaces(sl()))
    ..registerLazySingleton(() => AddRecentPlace(sl()))
    ..registerFactory(() => BookingBloc(sl(), sl(), sl()))
    ..registerFactory(() => PlaceSearchBloc(sl()))
    ..registerFactory(() => PlaceShortcutsBloc(sl(), sl()))
    ..registerFactory(() => PickOnMapBloc(sl()));
}
