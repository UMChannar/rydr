import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

abstract interface class PaymentMethodsRepository {
  /// The ways the rider can pay, cash first.
  Future<Result<List<PaymentMethod>>> getPaymentMethods();
}
