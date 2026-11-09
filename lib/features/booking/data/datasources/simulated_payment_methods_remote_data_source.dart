import 'package:rydr/features/booking/data/datasources/payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/payment_method_model.dart';

/// Stands in for the rider's saved payment methods until a payment backend
/// exists: cash and one mock Visa card, after a short delay. No real card data
/// is involved.
class SimulatedPaymentMethodsRemoteDataSource
    implements PaymentMethodsRemoteDataSource {
  const SimulatedPaymentMethodsRemoteDataSource({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  static const _documents = <Map<String, Object?>>[
    {'type': PaymentMethodModel.cashType},
    {'type': PaymentMethodModel.cardType, 'brand': 'Visa', 'last4': '4242'},
  ];

  @override
  Future<List<PaymentMethodModel>> fetch() async {
    await Future<void>.delayed(latency);
    return [for (final doc in _documents) PaymentMethodModel.fromMap(doc)];
  }
}
