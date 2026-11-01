import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/services/phone_number_validator.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_event.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_state.dart';

import '../../auth_fixtures.dart';

class _MockSendOtp extends Mock implements SendOtp {}

void main() {
  late _MockSendOtp sendOtp;

  setUpAll(() => registerFallbackValue(testPhone));
  setUp(() => sendOtp = _MockSendOtp());

  PhoneEntryBloc build() =>
      PhoneEntryBloc(sendOtp: sendOtp, validator: const PhoneNumberValidator());

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'typing updates the input without showing errors',
    build: build,
    act: (b) => b.add(const PhoneNumberChanged('30')),
    expect: () => [const PhoneEntryState(input: '30')],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'invalid submit shows an inline error and never calls the use case',
    build: build,
    act: (b) => b
      ..add(const PhoneNumberChanged('30'))
      ..add(const PhoneSubmitted()),
    expect: () => [
      const PhoneEntryState(input: '30'),
      const PhoneEntryState(
        input: '30',
        inputError: PhoneNumberError.tooShort,
        showErrors: true,
      ),
    ],
    verify: (_) => verifyNever(() => sendOtp(any())),
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'valid submit goes loading then success',
    setUp: () => when(
      () => sendOtp(testPhone),
    ).thenAnswer((_) async => const Ok(testChallenge)),
    build: build,
    act: (b) => b
      ..add(const PhoneNumberChanged('3001234567'))
      ..add(const PhoneSubmitted()),
    expect: () => [
      const PhoneEntryState(input: '3001234567'),
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.loading,
      ),
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.success,
      ),
    ],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'server failure is kept and cleared when typing again',
    setUp: () => when(
      () => sendOtp(any()),
    ).thenAnswer((_) async => const Err(AuthFailure('nope'))),
    build: build,
    act: (b) async {
      b
        ..add(const PhoneNumberChanged('3001234567'))
        ..add(const PhoneSubmitted());
      await Future<void>.delayed(Duration.zero);
      b.add(const PhoneNumberChanged('300123456'));
    },
    expect: () => [
      const PhoneEntryState(input: '3001234567'),
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.loading,
      ),
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.failure,
        failure: AuthFailure('nope'),
      ),
      const PhoneEntryState(input: '300123456'),
    ],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'after the first submit the input re-validates live',
    build: build,
    act: (b) => b
      ..add(const PhoneSubmitted())
      ..add(const PhoneNumberChanged('3001234567')),
    expect: () => [
      const PhoneEntryState(
        inputError: PhoneNumberError.empty,
        showErrors: true,
      ),
      const PhoneEntryState(input: '3001234567', showErrors: true),
    ],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'changing the country re-validates once errors are showing',
    build: build,
    seed: () => const PhoneEntryState(
      input: '501234567',
      showErrors: true,
      inputError: PhoneNumberError.tooShort,
    ),
    act: (b) => b.add(const CountryChanged(Countries.uae)),
    expect: () => [
      const PhoneEntryState(
        country: Countries.uae,
        input: '501234567',
        showErrors: true,
      ),
    ],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'changing the country before submit does not show errors',
    build: build,
    act: (b) => b.add(const CountryChanged(Countries.uae)),
    expect: () => [const PhoneEntryState(country: Countries.uae)],
  );

  blocTest<PhoneEntryBloc, PhoneEntryState>(
    'double submit is dropped while loading',
    setUp: () => when(() => sendOtp(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return const Ok(testChallenge);
    }),
    build: build,
    seed: () => const PhoneEntryState(input: '3001234567'),
    act: (b) => b
      ..add(const PhoneSubmitted())
      ..add(const PhoneSubmitted()),
    wait: const Duration(milliseconds: 30),
    verify: (_) => verify(() => sendOtp(any())).called(1),
  );

  test('canSubmit needs input and no request in flight', () {
    expect(const PhoneEntryState().canSubmit, isFalse);
    expect(const PhoneEntryState(input: '1').canSubmit, isTrue);
    expect(
      const PhoneEntryState(
        input: '1',
        status: PhoneEntryStatus.loading,
      ).canSubmit,
      isFalse,
    );
  });

  group('while loading', () {
    const loading = PhoneEntryState(
      input: '3001234567',
      status: PhoneEntryStatus.loading,
    );

    blocTest<PhoneEntryBloc, PhoneEntryState>(
      'ignores number changes',
      build: build,
      seed: () => loading,
      act: (b) => b.add(const PhoneNumberChanged('999')),
      expect: () => <PhoneEntryState>[],
    );

    blocTest<PhoneEntryBloc, PhoneEntryState>(
      'ignores country changes',
      build: build,
      seed: () => loading,
      act: (b) => b.add(const CountryChanged(Countries.uae)),
      expect: () => <PhoneEntryState>[],
    );
  });
}
