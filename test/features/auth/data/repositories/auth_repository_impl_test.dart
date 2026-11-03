import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/database/user_data_cleaner.dart';
import 'package:rydr/core/error/auth_error_codes.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rydr/features/auth/data/models/auth_user_model.dart';
import 'package:rydr/features/auth/data/models/otp_challenge_model.dart';
import 'package:rydr/features/auth/data/repositories/auth_repository_impl.dart';

import '../../auth_fixtures.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockCleaner extends Mock implements UserDataCleaner {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late _MockCleaner cleaner;
  late AuthRepositoryImpl repository;

  const model = AuthUserModel(uid: 'uid-1', phoneNumber: '+923001234567');
  const challengeModel = OtpChallengeModel(
    verificationId: 'vid-1',
    demoCode: '123456',
  );

  setUp(() {
    remote = _MockRemote();
    cleaner = _MockCleaner();
    when(() => cleaner.clearUserTables()).thenAnswer((_) async {});
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = AuthRepositoryImpl(
      remote: remote,
      cleaner: cleaner,
      logger: logger,
    );
  });

  Failure failureOf<T>(Result<T> r) => (r as Err<T>).failure;

  group('sendOtp', () {
    test('success stores the pending challenge', () async {
      when(
        () => remote.sendOtp('+923001234567'),
      ).thenAnswer((_) async => challengeModel);

      final result = await repository.sendOtp(testPhone);

      expect((result as Ok).value, testChallenge);
      final pending = await repository.getPendingChallenge();
      expect((pending as Ok).value, testChallenge);
    });

    final codes = {
      AuthErrorCodes.invalidPhoneNumber:
          "That phone number doesn't look right.",
      AuthErrorCodes.invalidCode:
          "That code isn't right. Check it and try again.",
      AuthErrorCodes.sessionExpired:
          'That code has expired. Request a new one.',
      AuthErrorCodes.tooManyRequests:
          'Too many attempts. Please wait a moment and request a new code.',
    };
    for (final entry in codes.entries) {
      test('${entry.key} maps to its message', () async {
        when(
          () => remote.sendOtp(any()),
        ).thenThrow(AuthException(code: entry.key));

        final result = await repository.sendOtp(testPhone);

        expect(failureOf(result), AuthFailure(entry.value));
      });
    }

    test('CacheException becomes CacheFailure', () async {
      when(() => remote.sendOtp(any())).thenThrow(const CacheException());

      expect(
        failureOf(await repository.sendOtp(testPhone)),
        const CacheFailure(),
      );
    });

    test('failure leaves no pending challenge', () async {
      when(() => remote.sendOtp(any())).thenThrow(const AuthException());

      await repository.sendOtp(testPhone);

      expect((await repository.getPendingChallenge() as Ok).value, isNull);
    });
  });

  group('verifyOtp', () {
    test('success returns the user and clears the pending challenge', () async {
      when(() => remote.sendOtp(any())).thenAnswer((_) async => challengeModel);
      when(
        () => remote.verifyOtp(verificationId: 'vid-1', code: '123456'),
      ).thenAnswer((_) async => model);
      await repository.sendOtp(testPhone);

      final result = await repository.verifyOtp(
        verificationId: 'vid-1',
        code: '123456',
      );

      expect((result as Ok).value, testUser);
      expect((await repository.getPendingChallenge() as Ok).value, isNull);
    });

    test('failure keeps the pending challenge', () async {
      when(() => remote.sendOtp(any())).thenAnswer((_) async => challengeModel);
      when(
        () => remote.verifyOtp(
          verificationId: any(named: 'verificationId'),
          code: any(named: 'code'),
        ),
      ).thenThrow(const AuthException(code: AuthErrorCodes.invalidCode));
      await repository.sendOtp(testPhone);

      final result = await repository.verifyOtp(
        verificationId: 'vid-1',
        code: '000000',
      );

      expect(result, isA<Err>());
      expect((await repository.getPendingChallenge() as Ok).value, isNotNull);
    });
  });

  group('signOut', () {
    test('clears the pending challenge', () async {
      when(() => remote.sendOtp(any())).thenAnswer((_) async => challengeModel);
      when(() => remote.signOut()).thenAnswer((_) async {});
      await repository.sendOtp(testPhone);

      final result = await repository.signOut();

      expect(result, isA<Ok<void>>());
      expect((await repository.getPendingChallenge() as Ok).value, isNull);
    });

    test('error becomes Err', () async {
      when(() => remote.signOut()).thenThrow(const CacheException());

      expect(failureOf(await repository.signOut()), const CacheFailure());
    });

    test('clears user tables before the remote sign out', () async {
      when(() => remote.signOut()).thenAnswer((_) async {});

      await repository.signOut();

      verifyInOrder([
        () => cleaner.clearUserTables(),
        () => remote.signOut(),
      ]);
    });

    test('a cleaner failure is a CacheFailure and skips the remote', () async {
      when(
        () => cleaner.clearUserTables(),
      ).thenThrow(const CacheException('db'));

      expect(failureOf(await repository.signOut()), const CacheFailure());
      verifyNever(() => remote.signOut());
    });
  });

  group('watchAuthState', () {
    test('maps models to entities', () async {
      when(
        () => remote.authStateChanges(),
      ).thenAnswer((_) => Stream.fromIterable([null, model]));

      final results = await repository.watchAuthState().toList();

      expect((results[0] as Ok).value, isNull);
      expect((results[1] as Ok).value, testUser);
    });

    test('stream errors become Err', () async {
      when(
        () => remote.authStateChanges(),
      ).thenAnswer((_) => Stream.error(const CacheException()));

      final results = await repository.watchAuthState().toList();

      expect(failureOf(results.single), const CacheFailure());
    });

    test('an error does not end the stream; the next user still arrives', () {
      Stream<AuthUserModel?> source() async* {
        yield* Stream<AuthUserModel?>.error(const CacheException());
        yield model;
      }

      when(() => remote.authStateChanges()).thenAnswer((_) => source());

      return repository.watchAuthState().toList().then((results) {
        expect(results, hasLength(2));
        expect(failureOf(results[0]), const CacheFailure());
        expect((results[1] as Ok).value, testUser);
      });
    });
  });
}
