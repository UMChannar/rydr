import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/app.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/storage/first_run_cleanup.dart';
import 'package:rydr/core/utils/app_bloc_observer.dart';
import 'package:rydr/core/utils/app_logger.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  LicenseRegistry.addLicense(() async* {
    final manropeLicense = await rootBundle.loadString(
      'assets/fonts/manrope/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Manrope'], manropeLicense);
  });

  final logger = AppLogger();

  FlutterError.onError = (details) {
    logger.error(
      'Flutter framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Uncaught async error', error: error, stackTrace: stackTrace);
    return true;
  };

  await configureDependencies(logger: logger);
  Bloc.observer = AppBlocObserver(logger);
  await resetSecureStorageOnFirstRun(
    prefs: sl(),
    secureStorage: sl(),
    logger: logger,
  );

  runApp(RydrApp(router: createAppRouter()));
}
