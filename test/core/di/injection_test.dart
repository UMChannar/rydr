import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/database/user_data_cleaner.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/network/connectivity_service.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/booking/data/datasources/osrm_route_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/photon_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/domain/repositories/fare_config_repository.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';
import 'package:rydr/features/booking/domain/usecases/get_ride_quote.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/repositories/driver_directory_repository.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/domain/usecases/watch_open_ride_requests.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MockLogger extends Mock implements AppLogger {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late _MockLogger logger;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    logger = _MockLogger();
    await sl.reset();
    await configureDependencies(
      logger: logger,
      databasePath: inMemoryDatabasePath,
    );
  });

  tearDown(() => sl.reset());

  test('registers the core singletons', () {
    expect(sl<Clock>(), isA<SystemClock>());
    expect(sl<Database>().isOpen, isTrue);
    expect(sl<DbChangeNotifier>(), isA<DbChangeNotifier>());
    expect(sl<UserDataCleaner>(), isA<UserDataCleaner>());
    expect(sl<PreferencesService>(), isA<SharedPreferencesService>());
    expect(sl<AppLogger>(), same(logger));
  });

  test('registers the platform services lazily', () {
    expect(sl.isRegistered<SecureStorageService>(), isTrue);
    expect(sl.isRegistered<ConnectivityService>(), isTrue);
  });

  test('registers the auth feature and the ticker', () {
    expect(sl.isRegistered<AuthRepository>(), isTrue);
    expect(sl<Ticker>(), isA<Ticker>());
  });

  test('registers the profile feature as an app-scoped bloc', () {
    expect(sl.isRegistered<UserProfileRepository>(), isTrue);
    expect(sl<UserProfileBloc>(), same(sl<UserProfileBloc>()));
  });

  test('registers the booking feature with live places by default', () {
    expect(sl.isRegistered<PlacesRepository>(), isTrue);
    expect(sl.isRegistered<SavedPlacesRepository>(), isTrue);
    expect(
      sl<PlaceSearchRemoteDataSource>(),
      isA<PhotonPlaceSearchRemoteDataSource>(),
    );
  });

  test('registers live OSRM routing and the quote use case', () {
    expect(sl<RouteRemoteDataSource>(), isA<OsrmRouteRemoteDataSource>());
    expect(sl<FareConfigRepository>(), isA<FareConfigRepository>());
    expect(sl<GetRideQuote>(), isA<GetRideQuote>());
  });

  test('registers the onboarding cubits as factories', () {
    expect(sl<OnboardingCubit>(), isNot(same(sl<OnboardingCubit>())));
    expect(sl<RoleSelectCubit>(), isNot(same(sl<RoleSelectCubit>())));
  });

  test('registers the driver availability bloc as a factory', () {
    expect(sl.isRegistered<DriverAvailabilityRepository>(), isTrue);
    expect(
      sl<DriverAvailabilityBloc>(),
      isNot(same(sl<DriverAvailabilityBloc>())),
    );
  });

  test('registers the incoming request bloc as a factory', () {
    expect(
      sl<IncomingRequestBloc>(),
      isNot(same(sl<IncomingRequestBloc>())),
    );
  });

  test('registers the open ride requests feed', () {
    expect(sl<RideRemoteDataSource>(), isA<RideRemoteDataSource>());
    expect(sl<WatchOpenRideRequests>(), isA<WatchOpenRideRequests>());
  });

  test('registers the assigned driver tracking pieces', () {
    expect(sl<WatchDriverLocation>(), isA<WatchDriverLocation>());
    expect(sl<GetDriverProfile>(), isA<GetDriverProfile>());
    expect(sl<DriverDirectoryRepository>(), isA<DriverDirectoryRepository>());
    expect(sl<SimulatedTripDriver>(), isA<SimulatedTripDriver>());
    expect(
      sl<DriverTrackingBloc>(),
      isNot(same(sl<DriverTrackingBloc>())),
    );
  });

  test('reset closes the auth bloc', () async {
    final bloc = sl<AuthBloc>();

    await sl.reset();

    expect(bloc.isClosed, isTrue);
  });

  test('reset closes the database', () async {
    final db = sl<Database>();

    await sl.reset();

    expect(db.isOpen, isFalse);
  });
}
