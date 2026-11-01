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
import 'package:rydr/core/widgets/startup_error_app.dart';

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
    logFailure(
      logger,
      'Flutter framework error',
      details.exception,
      details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logFailure(logger, 'Uncaught async error', error, stackTrace);
    return true;
  };

  await _start(logger);
}

Future<void> _start(AppLogger logger) async {
  try {
    // A failed attempt may have left registrations behind. reset() is a no-op
    // on the first call and disposes registered singletons otherwise (the
    // database closes itself via its dispose callback), so a retry starts
    // from a clean container and can reopen the database.
    await sl.reset();
    await configureDependencies(logger: logger);
    Bloc.observer = AppBlocObserver(logger);
    await resetSecureStorageOnFirstRun(
      prefs: sl(),
      secureStorage: sl(),
      logger: logger,
    );

    runApp(RydrApp(router: createAppRouter()));
  } catch (e, st) {
    logFailure(logger, 'Startup failed', e, st);
    runApp(StartupErrorApp(onRetry: () => _start(logger)));
  }
}
