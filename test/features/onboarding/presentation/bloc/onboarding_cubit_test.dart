import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_state.dart';

class _MockCompleteOnboarding extends Mock implements CompleteOnboarding {}

void main() {
  late _MockCompleteOnboarding completeOnboarding;

  setUp(() => completeOnboarding = _MockCompleteOnboarding());

  OnboardingCubit build() =>
      OnboardingCubit(completeOnboarding: completeOnboarding);

  test('starts on the first page', () {
    expect(build().state, const OnboardingState());
    expect(build().state.isLastPage, isFalse);
  });

  blocTest<OnboardingCubit, OnboardingState>(
    'pageChanged updates the index',
    build: build,
    act: (c) => c
      ..pageChanged(1)
      ..pageChanged(2),
    expect: () => [
      const OnboardingState(pageIndex: 1),
      const OnboardingState(pageIndex: 2),
    ],
    verify: (c) => expect(c.state.isLastPage, isTrue),
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'completeRequested success',
    setUp: () => when(
      () => completeOnboarding(const NoParams()),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (c) => c.completeRequested(),
    expect: () => [
      const OnboardingState(status: OnboardingStatus.completing),
      const OnboardingState(status: OnboardingStatus.completed),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'completeRequested failure still completes and carries the failure',
    setUp: () => when(
      () => completeOnboarding(const NoParams()),
    ).thenAnswer((_) async => const Err(CacheFailure())),
    build: build,
    seed: () => const OnboardingState(pageIndex: 1),
    act: (c) => c.completeRequested(),
    expect: () => [
      const OnboardingState(
        pageIndex: 1,
        status: OnboardingStatus.completing,
      ),
      const OnboardingState(
        pageIndex: 1,
        status: OnboardingStatus.completed,
        failure: CacheFailure(),
      ),
    ],
  );

  test('a double tap completes once', () async {
    final gate = Completer<Result<void>>();
    when(
      () => completeOnboarding(const NoParams()),
    ).thenAnswer((_) => gate.future);
    final cubit = build();

    final first = cubit.completeRequested();
    final second = cubit.completeRequested();
    gate.complete(const Ok(null));
    await Future.wait([first, second]);

    verify(() => completeOnboarding(const NoParams())).called(1);
    expect(cubit.state.status, OnboardingStatus.completed);
  });
}
