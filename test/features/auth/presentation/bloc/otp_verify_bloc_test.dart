import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/get_pending_otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp_params.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_event.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_state.dart';

import '../../auth_fixtures.dart';

class _MockGetPending extends Mock implements GetPendingOtpChallenge {}

class _MockVerifyOtp extends Mock implements VerifyOtp {}

class _MockSendOtp extends Mock implements SendOtp {}

class _FakeTicker extends Ticker {
  const _FakeTicker();

  @override
  Stream<int> countdown(
    int from, {
    Duration interval = const Duration(seconds: 1),
  }) => Stream.fromIterable([2, 1, 0]);
}

void main() {
  late _MockGetPending getPending;
  late _MockVerifyOtp verifyOtp;
  late _MockSendOtp sendOtp;

  const params = VerifyOtpParams(verificationId: 'vid-1', code: '123456');
  const newChallenge = OtpChallenge(
    verificationId: 'vid-2',
    phoneNumber: testPhone,
    demoCode: '123456',
  );

  setUpAll(() {
    registerFallbackValue(params);
    registerFallbackValue(testPhone);
  });

  setUp(() {
    getPending = _MockGetPending();
    verifyOtp = _MockVerifyOtp();
    sendOtp = _MockSendOtp();
    when(
      () => getPending(const NoParams()),
    ).thenAnswer((_) async => const Ok(testChallenge));
  });

  OtpVerifyBloc build() => OtpVerifyBloc(
    getPendingOtpChallenge: getPending,
    verifyOtp: verifyOtp,
    sendOtp: sendOtp,
    ticker: const _FakeTicker(),
  );

  const ready = OtpVerifyState(
    status: OtpVerifyStatus.ready,
    challenge: testChallenge,
    resendSecondsLeft: 30,
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'started loads the challenge and runs the countdown',
    build: build,
    act: (b) => b.add(const OtpVerifyStarted()),
    expect: () => [
      ready,
      ready.copyWith(resendSecondsLeft: 2),
      ready.copyWith(resendSecondsLeft: 1),
      ready.copyWith(resendSecondsLeft: 0),
    ],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'started without a challenge reports missingChallenge',
    setUp: () => when(
      () => getPending(const NoParams()),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (b) => b.add(const OtpVerifyStarted()),
    expect: () => [
      const OtpVerifyState(
        status: OtpVerifyStatus.missingChallenge,
        resendSecondsLeft: 30,
      ),
    ],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'code input keeps digits only and caps at 6',
    build: build,
    seed: () => ready,
    act: (b) => b.add(const OtpCodeChanged('1a2')),
    expect: () => [ready.copyWith(code: '12')],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'the 6th digit auto-submits and succeeds',
    setUp: () => when(
      () => verifyOtp(params),
    ).thenAnswer((_) async => const Ok(testUser)),
    build: build,
    seed: () => ready,
    act: (b) => b.add(const OtpCodeChanged('123456')),
    expect: () => [
      ready.copyWith(code: '123456'),
      ready.copyWith(code: '123456', status: OtpVerifyStatus.verifying),
      ready.copyWith(code: '123456', status: OtpVerifyStatus.success),
    ],
    verify: (_) => verify(() => verifyOtp(params)).called(1),
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'a failed verification clears the code and shows the failure',
    setUp: () => when(
      () => verifyOtp(any()),
    ).thenAnswer((_) async => const Err(AuthFailure('wrong'))),
    build: build,
    seed: () => ready,
    act: (b) => b.add(const OtpCodeChanged('000000')),
    expect: () => [
      ready.copyWith(code: '000000'),
      ready.copyWith(code: '000000', status: OtpVerifyStatus.verifying),
      ready.copyWith(
        status: OtpVerifyStatus.failure,
        failure: const AuthFailure('wrong'),
      ),
    ],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'typing after a failure clears it',
    build: build,
    seed: () => ready.copyWith(
      status: OtpVerifyStatus.failure,
      failure: const AuthFailure('wrong'),
    ),
    act: (b) => b.add(const OtpCodeChanged('1')),
    expect: () => [ready.copyWith(code: '1')],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'submit with fewer than 6 digits does nothing',
    build: build,
    seed: () => ready.copyWith(code: '123'),
    act: (b) => b.add(const OtpSubmitted()),
    expect: () => <OtpVerifyState>[],
    verify: (_) => verifyNever(() => verifyOtp(any())),
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'resend is blocked while the countdown is running',
    build: build,
    seed: () => ready.copyWith(resendSecondsLeft: 5),
    act: (b) => b.add(const OtpResendRequested()),
    expect: () => <OtpVerifyState>[],
    verify: (_) => verifyNever(() => sendOtp(any())),
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'resend gets a new challenge, clears the code and restarts the countdown',
    setUp: () => when(
      () => sendOtp(testPhone),
    ).thenAnswer((_) async => const Ok(newChallenge)),
    build: build,
    seed: () => ready.copyWith(resendSecondsLeft: 0, code: '12'),
    act: (b) => b.add(const OtpResendRequested()),
    expect: () => [
      ready.copyWith(resendSecondsLeft: 0, code: '12', isResending: true),
      const OtpVerifyState(
        status: OtpVerifyStatus.ready,
        challenge: newChallenge,
        resendSecondsLeft: 30,
      ),
      const OtpVerifyState(
        status: OtpVerifyStatus.ready,
        challenge: newChallenge,
        resendSecondsLeft: 2,
      ),
      const OtpVerifyState(
        status: OtpVerifyStatus.ready,
        challenge: newChallenge,
        resendSecondsLeft: 1,
      ),
      const OtpVerifyState(
        status: OtpVerifyStatus.ready,
        challenge: newChallenge,
        resendSecondsLeft: 0,
      ),
    ],
  );

  blocTest<OtpVerifyBloc, OtpVerifyState>(
    'a failed resend shows the failure',
    setUp: () => when(
      () => sendOtp(testPhone),
    ).thenAnswer((_) async => const Err(AuthFailure('later'))),
    build: build,
    seed: () => ready.copyWith(resendSecondsLeft: 0),
    act: (b) => b.add(const OtpResendRequested()),
    expect: () => [
      ready.copyWith(resendSecondsLeft: 0, isResending: true),
      ready.copyWith(
        resendSecondsLeft: 0,
        status: OtpVerifyStatus.failure,
        failure: const AuthFailure('later'),
      ),
    ],
  );

  group('closing during an await', () {
    Future<List<Object>> runAndClose(
      Future<void> Function(OtpVerifyBloc bloc, Completer<void> gate) body,
    ) async {
      final errors = <Object>[];
      final gate = Completer<void>();
      await runZonedGuarded(() async {
        final bloc = build();
        await body(bloc, gate);
        await bloc.close();
        gate.complete();
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
      }, (e, _) => errors.add(e));
      return errors;
    }

    test('a gated resend does not add events after close', () async {
      final result = Completer<Result<OtpChallenge>>();
      when(() => sendOtp(any())).thenAnswer((_) => result.future);

      final errors = <Object>[];
      await runZonedGuarded(() async {
        final bloc = OtpVerifyBloc(
          getPendingOtpChallenge: getPending,
          verifyOtp: verifyOtp,
          sendOtp: sendOtp,
          ticker: const _FakeTicker(),
        )..emit(ready.copyWith(resendSecondsLeft: 0));
        bloc.add(const OtpResendRequested());
        await Future<void>.delayed(Duration.zero);
        await bloc.close();
        result.complete(const Ok(newChallenge));
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
      }, (e, _) => errors.add(e));

      expect(errors, isEmpty);
    });

    test('a gated start does not add events after close', () async {
      final errors = await runAndClose((bloc, gate) async {
        when(() => getPending(const NoParams())).thenAnswer((_) async {
          await gate.future;
          return const Ok(testChallenge);
        });
        bloc.add(const OtpVerifyStarted());
        await Future<void>.delayed(Duration.zero);
      });

      expect(errors, isEmpty);
    });
  });
}
