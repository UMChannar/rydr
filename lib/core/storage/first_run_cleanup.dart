import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/app_logger.dart';

/// The iOS Keychain survives uninstall, so wipe it on the first launch.
Future<void> resetSecureStorageOnFirstRun({
  required PreferencesService prefs,
  required SecureStorageService secureStorage,
  required AppLogger logger,
}) async {
  if (prefs.firstRunDone) return;
  try {
    await secureStorage.deleteAll();
    await prefs.setFirstRunDone();
  } on CacheException catch (e, st) {
    logger.warning(
      'First-run secure storage reset failed',
      error: e,
      stackTrace: st,
    );
  }
}
