import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/repositories/payment_methods_repository.dart';
import 'package:rydr/features/booking/domain/usecases/get_payment_methods.dart';

class _MockRepository extends Mock implements PaymentMethodsRepository {}

void main() {
  late _MockRepository repository;
  late GetPaymentMethods useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = GetPaymentMethods(repository);
  });

  test('returns the repository methods', () async {
    when(
      () => repository.getPaymentMethods(),
    ).thenAnswer((_) async => const Ok([CashPayment()]));
    final result = await useCase(const NoParams());
    expect((result as Ok<List<PaymentMethod>>).value, const [CashPayment()]);
  });

  test('returns the repository failure', () async {
    when(
      () => repository.getPaymentMethods(),
    ).thenAnswer((_) async => const Err(NetworkFailure()));
    final result = await useCase(const NoParams());
    expect(
      (result as Err<List<PaymentMethod>>).failure,
      const NetworkFailure(),
    );
  });
}
