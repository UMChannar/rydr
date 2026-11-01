import 'dart:async';

import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';

// guard lives in core/error because every feature repository shares it, and it
// sits next to the types it translates between. It catches everything (not
// just AppException) so that no raw error ever escapes a repository: anything
// unexpected becomes an UnexpectedFailure the UI can show safely.

Future<Result<T>> guard<T>(
  Future<T> Function() body, {
  required AppLogger logger,
}) async {
  try {
    return Ok(await body());
  } catch (e, st) {
    return Err(mapErrorToFailure(e, st, logger: logger));
  }
}

Stream<Result<T>> guardStream<T>(
  Stream<T> Function() source, {
  required AppLogger logger,
}) {
  final Stream<T> stream;
  try {
    stream = source();
  } catch (e, st) {
    return Stream.value(Err(mapErrorToFailure(e, st, logger: logger)));
  }
  return stream
      .map<Result<T>>(Ok.new)
      .transform(
        StreamTransformer<Result<T>, Result<T>>.fromHandlers(
          handleError: (e, st, sink) =>
              sink.add(Err(mapErrorToFailure(e, st, logger: logger))),
        ),
      );
}

Failure mapErrorToFailure(
  Object error,
  StackTrace stackTrace, {
  required AppLogger logger,
}) {
  logger.error(
    'Data call failed: ${error.runtimeType}',
    error: error,
    stackTrace: stackTrace,
  );
  return switch (error) {
    ServerException() => const ServerFailure(),
    CacheException() => const CacheFailure(),
    NetworkException() => const NetworkFailure(),
    // The auth branch maps AuthException.code to specific messages here.
    AuthException() => const AuthFailure(),
    _ => const UnexpectedFailure(),
  };
}
