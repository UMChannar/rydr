import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/first_run_cleanup.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/app_logger.dart';

class _MockPrefs extends Mock implements PreferencesService {}

class _MockSecure extends Mock implements SecureStorageService {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockPrefs prefs;
  late _MockSecure secure;
  late _MockLogger logger;

  setUp(() {
    prefs = _MockPrefs();
    secure = _MockSecure();
    logger = _MockLogger();
    when(() => prefs.setFirstRunDone()).thenAnswer((_) async {});
    when(() => secure.deleteAll()).thenAnswer((_) async {});
  });

  Future<void> run() => resetSecureStorageOnFirstRun(
    prefs: prefs,
    secureStorage: secure,
    logger: logger,
  );

  test('first run wipes secure storage and sets the flag', () async {
    when(() => prefs.firstRunDone).thenReturn(false);

    await run();

    verifyInOrder([
      () => secure.deleteAll(),
      () => prefs.setFirstRunDone(),
    ]);
  });

  test('does nothing when already done', () async {
    when(() => prefs.firstRunDone).thenReturn(true);

    await run();

    verifyNever(() => secure.deleteAll());
    verifyNever(() => prefs.setFirstRunDone());
  });

  test(
    'logs a warning and keeps the flag unset when deleteAll fails',
    () async {
      when(() => prefs.firstRunDone).thenReturn(false);
      when(() => secure.deleteAll()).thenThrow(const CacheException('x'));
      when(
        () => logger.warning(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).thenReturn(null);

      await run();

      verifyNever(() => prefs.setFirstRunDone());
      verify(
        () => logger.warning(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test('swallows a non-CacheException from setFirstRunDone', () async {
    when(() => prefs.firstRunDone).thenReturn(false);
    when(() => prefs.setFirstRunDone()).thenThrow(StateError('x'));
    when(
      () => logger.warning(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);

    await expectLater(run(), completes);

    verify(
      () => logger.warning(
        'First-run secure storage reset failed: StateError',
        error: null,
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  });
}
