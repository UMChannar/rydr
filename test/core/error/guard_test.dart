import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/auth_error_codes.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockLogger logger;

  setUp(() {
    logger = _MockLogger();
  });

  void stubLogger() {
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
  }

  void verifyErrorLoggedOnce() {
    verify(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
  }

  group('guard', () {
    test('success gives Ok and never logs an error', () async {
      final result = await guard(() async => 42, logger: logger);

      expect(result, isA<Ok<int>>());
      expect((result as Ok<int>).value, 42);
      verifyNever(
        () => logger.error(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      );
    });

    test('works with void', () async {
      final result = await guard<void>(() async {}, logger: logger);

      expect(result, isA<Ok<void>>());
    });

    final cases = <String, (Object, Failure)>{
      'ServerException': (const ServerException(), const ServerFailure()),
      'CacheException': (const CacheException(), const CacheFailure()),
      'NetworkException': (const NetworkException(), const NetworkFailure()),
      'AuthException': (const AuthException(), const AuthFailure()),
      'AuthException invalid phone': (
        const AuthException(code: AuthErrorCodes.invalidPhoneNumber),
        const AuthFailure("That phone number doesn't look right."),
      ),
      'AuthException invalid code': (
        const AuthException(code: AuthErrorCodes.invalidCode),
        const AuthFailure("That code isn't right. Check it and try again."),
      ),
      'AuthException expired': (
        const AuthException(code: AuthErrorCodes.sessionExpired),
        const AuthFailure('That code has expired. Request a new one.'),
      ),
      'AuthException too many': (
        const AuthException(code: AuthErrorCodes.tooManyRequests),
        const AuthFailure(
          'Too many attempts. Please wait a moment and request a new code.',
        ),
      ),
      'AuthException unknown code': (
        const AuthException(code: 'something-else'),
        const AuthFailure(),
      ),
      'StateError': (StateError('boom'), const UnexpectedFailure()),
      'TypeError': (TypeError(), const UnexpectedFailure()),
    };

    for (final entry in cases.entries) {
      test('${entry.key} maps to ${entry.value.$2.runtimeType}', () async {
        stubLogger();

        final result = await guard<int>(
          () async => throw entry.value.$1,
          logger: logger,
        );

        expect(result, isA<Err<int>>());
        expect((result as Err<int>).failure, entry.value.$2);
      });
    }

    test('logs error exactly once on failure', () async {
      stubLogger();

      await guard<int>(
        () async => throw const ServerException(),
        logger: logger,
      );

      verifyErrorLoggedOnce();
    });

    test('logs a non-AppException without the error object', () async {
      stubLogger();

      await guard<int>(
        () async => throw StateError('user@example.com'),
        logger: logger,
      );

      final captured = verify(
        () => logger.error(
          captureAny(),
          error: captureAny(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).captured;
      expect(captured[0], 'Data call failed: StateError');
      expect(captured[1], isNull);
    });

    test('logs an AppException with the error object', () async {
      stubLogger();
      const exception = ServerException('timeout');

      await guard<int>(() async => throw exception, logger: logger);

      verify(
        () => logger.error(
          any(),
          error: exception,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('Result can be switched over exhaustively', () async {
      final result = await guard(() async => 1, logger: logger);

      final label = switch (result) {
        Ok(:final value) => 'ok $value',
        Err(:final failure) => 'err ${failure.message}',
      };

      expect(label, 'ok 1');
    });
  });

  group('guardStream', () {
    test('values become Ok', () async {
      final results = await guardStream(
        () => Stream.fromIterable([1, 2]),
        logger: logger,
      ).toList();

      expect(results.map((r) => (r as Ok<int>).value), [1, 2]);
    });

    test('an error becomes Err and later values still arrive', () async {
      stubLogger();
      Stream<int> source() async* {
        yield 1;
        yield* Stream<int>.error(const ServerException());
        yield 2;
      }

      final results = await guardStream(source, logger: logger).toList();

      expect(results, hasLength(3));
      expect(results[0], isA<Ok<int>>());
      expect((results[1] as Err<int>).failure, const ServerFailure());
      expect(results[2], isA<Ok<int>>());
    });

    test('cancelling the subscription cancels the source', () async {
      var cancelled = false;
      final controller = StreamController<int>(
        onCancel: () => cancelled = true,
      );

      final sub = guardStream(() => controller.stream, logger: logger).listen(
        (_) {},
      );
      await sub.cancel();

      expect(cancelled, isTrue);
      await controller.close();
    });

    test('a sync throw gives a single Err', () async {
      stubLogger();

      final results = await guardStream<int>(
        () => throw const CacheException(),
        logger: logger,
      ).toList();

      expect(results, hasLength(1));
      expect((results.single as Err<int>).failure, const CacheFailure());
      verifyErrorLoggedOnce();
    });
  });
}
