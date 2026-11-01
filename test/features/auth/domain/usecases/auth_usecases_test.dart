import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';
import 'package:rydr/features/auth/domain/usecases/get_pending_otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/domain/usecases/sign_out.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp_params.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';

import '../../auth_fixtures.dart';

class _MockRepository extends Mock implements AuthRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('SendOtp delegates and passes Ok through', () async {
    when(
      () => repository.sendOtp(testPhone),
    ).thenAnswer((_) async => const Ok(testChallenge));

    final result = await SendOtp(repository)(testPhone);

    expect((result as Ok).value, testChallenge);
  });

  test('SendOtp passes Err through', () async {
    when(
      () => repository.sendOtp(testPhone),
    ).thenAnswer((_) async => const Err(AuthFailure()));

    final result = await SendOtp(repository)(testPhone);

    expect(result, isA<Err>());
  });

  test('VerifyOtp delegates with id and code', () async {
    when(
      () => repository.verifyOtp(verificationId: 'v', code: '123456'),
    ).thenAnswer((_) async => const Ok(testUser));

    final result = await VerifyOtp(
      repository,
    )(const VerifyOtpParams(verificationId: 'v', code: '123456'));

    expect((result as Ok).value, testUser);
  });

  test('VerifyOtp passes Err through', () async {
    when(
      () => repository.verifyOtp(verificationId: 'v', code: '1'),
    ).thenAnswer((_) async => const Err(AuthFailure('x')));

    final result = await VerifyOtp(
      repository,
    )(const VerifyOtpParams(verificationId: 'v', code: '1'));

    expect((result as Err).failure, const AuthFailure('x'));
  });

  test('GetPendingOtpChallenge delegates', () async {
    when(
      () => repository.getPendingChallenge(),
    ).thenAnswer((_) async => const Ok(testChallenge));

    final result = await GetPendingOtpChallenge(repository)(const NoParams());

    expect((result as Ok).value, testChallenge);
  });

  test('WatchAuthState delegates the stream', () async {
    when(() => repository.watchAuthState()).thenAnswer(
      (_) => Stream<Result<AuthUser?>>.fromIterable(const [
        Ok(null),
        Ok(testUser),
      ]),
    );

    final results = await WatchAuthState(repository)(const NoParams()).toList();

    expect(results, hasLength(2));
  });

  test('SignOut delegates', () async {
    when(
      () => repository.signOut(),
    ).thenAnswer((_) async => const Err<void>(AuthFailure()));

    final result = await SignOut(repository)(const NoParams());

    expect(result, isA<Err<void>>());
    verify(() => repository.signOut()).called(1);
  });
}
