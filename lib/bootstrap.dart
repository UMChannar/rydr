import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/app.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/app_guards.dart';
import 'package:rydr/core/storage/first_run_cleanup.dart';
import 'package:rydr/core/utils/app_bloc_observer.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/widgets/startup_error_app.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final logger = AppLogger();

  // Installed first so nothing below can fail without being logged.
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

  // Registration is synchronous; the license file is only read when shown.
  LicenseRegistry.addLicense(() async* {
    final manropeLicense = await rootBundle.loadString(
      'assets/fonts/manrope/OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(['Manrope'], manropeLicense);
  });

  await _start(logger);
}

Future<void> _start(AppLogger logger) async {
  try {
    // A failed attempt may have left registrations behind. reset() is a no-op
    // on the first call and disposes registered singletons otherwise (the
    // database closes itself via its dispose callback), so a retry starts
    // from a clean container and can reopen the database.
    await sl.reset();
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await configureDependencies(logger: logger);
    Bloc.observer = AppBlocObserver(logger);
    await resetSecureStorageOnFirstRun(
      prefs: sl(),
      secureStorage: sl(),
      logger: logger,
    );

    // The session is read from secure storage, so this must come after the
    // first-run reset above.
    final authBloc = sl<AuthBloc>()..add(const AuthSubscriptionRequested());
    final profileBloc = sl<UserProfileBloc>()
      ..add(const UserProfileSubscriptionRequested());
    final router = createAppRouter(
      refreshListenable: appRefreshListenable(
        authBloc: authBloc,
        profileBloc: profileBloc,
      ),
      guards: appGuards(
        authBloc: authBloc,
        profileBloc: profileBloc,
        prefs: sl(),
      ),
    );

    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserProfileBloc>.value(value: profileBloc),
        ],
        child: RydrApp(router: router),
      ),
    );
  } catch (e, st) {
    logFailure(logger, 'Startup failed', e, st);
    runApp(StartupErrorApp(onRetry: () => _start(logger)));
  }
}
