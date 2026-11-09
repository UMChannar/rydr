import 'package:rydr/features/booking/data/models/payment_method_model.dart';

abstract interface class PaymentMethodsRemoteDataSource {
  /// Throws [NetworkException] or [ServerException].
  Future<List<PaymentMethodModel>> fetch();
}
