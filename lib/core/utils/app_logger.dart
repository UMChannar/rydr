import 'package:logger/logger.dart';
import 'package:rydr/core/error/exceptions.dart';

/// Debug-only logger. Release builds print nothing.
///
/// Never log PII (names, phones, emails, uids, coordinates).
class AppLogger {
  AppLogger({Logger? logger})
    : _logger =
          logger ??
          Logger(printer: PrettyPrinter(methodCount: 0, errorMethodCount: 8));

  final Logger _logger;

  void debug(String message) {
    assert(() {
      _logger.d(message);
      return true;
    }());
  }

  void info(String message) {
    assert(() {
      _logger.i(message);
      return true;
    }());
  }

  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    assert(() {
      _logger.w(message, error: error, stackTrace: stackTrace);
      return true;
    }());
  }

  void error(String message, {Object? error, StackTrace? stackTrace}) {
    assert(() {
      _logger.e(message, error: error, stackTrace: stackTrace);
      return true;
    }());
  }
}

/// Logs a caught error without leaking PII.
///
/// Only [AppException] objects are passed through in full, because their
/// messages are documented as PII-free. Anything else (third-party or
/// framework errors) can embed user data in its message, so only its type is
/// logged, together with the stack trace.
void logFailure(
  AppLogger logger,
  String context,
  Object error,
  StackTrace? stackTrace, {
  bool asWarning = false,
}) {
  final message = '$context: ${error.runtimeType}';
  final safeError = error is AppException ? error : null;
  if (asWarning) {
    logger.warning(message, error: safeError, stackTrace: stackTrace);
  } else {
    logger.error(message, error: safeError, stackTrace: stackTrace);
  }
}
