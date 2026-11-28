import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:rydr/core/config/env.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/database/user_data_cleaner.dart';
import 'package:rydr/core/network/connectivity_service.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/demo_location_service.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/services/geolocator_location_service.dart';
import 'package:rydr/core/services/image_picker_photo_picker.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/services/photo_picker.dart';
import 'package:rydr/core/services/share_plus_share_service.dart';
import 'package:rydr/core/services/share_service.dart';
import 'package:rydr/core/services/url_launcher_external_launcher.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/auth_injection.dart';
import 'package:rydr/features/booking/booking_injection.dart';
import 'package:rydr/features/driver/driver_injection.dart';
import 'package:rydr/features/earnings/earnings_injection.dart';
import 'package:rydr/features/ride_history/ride_history_injection.dart';
import 'package:rydr/features/onboarding/onboarding_injection.dart';
import 'package:rydr/features/profile/profile_injection.dart';
import 'package:rydr/features/ride/ride_injection.dart';
import 'package:rydr/features/rider_home/rider_home_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

final sl = GetIt.instance;

Future<void> configureDependencies({
  required AppLogger logger,
  String? databasePath,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final database = await AppDatabase.open(path: databasePath);

  sl
    ..registerSingleton<AppLogger>(logger)
    ..registerSingleton<Clock>(const SystemClock())
    ..registerLazySingleton<Ticker>(() => const Ticker())
    ..registerSingleton<Database>(database, dispose: (db) => db.close())
    ..registerSingleton<DbChangeNotifier>(DbChangeNotifier())
    ..registerLazySingleton<UserDataCleaner>(
      () => UserDataCleaner(sl(), sl()),
    )
    ..registerSingleton<PreferencesService>(SharedPreferencesService(prefs))
    ..registerLazySingleton<SecureStorageService>(
      () => const FlutterSecureStorageService(
        FlutterSecureStorage(
          iOptions: IOSOptions(
            accessibility: KeychainAccessibility.first_unlock,
          ),
        ),
      ),
    )
    ..registerLazySingleton<PhotoPicker>(() => ImagePickerPhotoPicker())
    ..registerLazySingleton<ExternalLauncher>(
      () => UrlLauncherExternalLauncher(logger: sl()),
    )
    ..registerLazySingleton<ShareService>(
      () => SharePlusShareService(logger: sl()),
    )
    ..registerLazySingleton<LocationService>(
      () => Env.demoMode
          ? const DemoLocationService(
              GeolocatorLocationService(),
              AppConstants.defaultMapCenter,
            )
          : const GeolocatorLocationService(),
    )
    ..registerLazySingleton<http.Client>(
      http.Client.new,
      dispose: (client) => client.close(),
    )
    ..registerLazySingleton(
      () => JsonHttpClient(sl<http.Client>(), userAgent: Env.httpUserAgent),
    )
    ..registerLazySingleton<ConnectivityService>(
      () => ConnectivityPlusService(Connectivity()),
    );

  registerAuthFeature(sl);
  registerProfileFeature(sl);
  registerOnboardingFeature(sl);
  registerBookingFeature(sl, demoMode: Env.demoMode);
  registerRiderHomeFeature(sl);
  registerRideFeature(sl, demoMode: Env.demoMode);
  registerDriverFeature(sl, demoMode: Env.demoMode);
  registerEarningsFeature(sl);
  registerRideHistoryFeature(sl);
}
