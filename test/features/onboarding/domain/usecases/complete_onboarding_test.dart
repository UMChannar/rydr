import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rydr/features/onboarding/domain/usecases/complete_onboarding.dart';

class _MockRepository extends Mock implements OnboardingRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('delegates and passes Ok through', () async {
    when(
      () => repository.markOnboardingSeen(),
    ).thenAnswer((_) async => const Ok(null));

    final result = await CompleteOnboarding(repository)(const NoParams());

    expect(result, isA<Ok<void>>());
    verify(() => repository.markOnboardingSeen()).called(1);
  });

  test('passes Err through', () async {
    when(
      () => repository.markOnboardingSeen(),
    ).thenAnswer((_) async => const Err(CacheFailure()));

    final result = await CompleteOnboarding(repository)(const NoParams());

    expect((result as Err).failure, const CacheFailure());
  });
}
