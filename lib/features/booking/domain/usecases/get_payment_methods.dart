import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/repositories/payment_methods_repository.dart';

class GetPaymentMethods implements UseCase<List<PaymentMethod>, NoParams> {
  const GetPaymentMethods(this._repository);

  final PaymentMethodsRepository _repository;

  @override
  Future<Result<List<PaymentMethod>>> call(NoParams params) =>
      _repository.getPaymentMethods();
}
