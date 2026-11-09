import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/data/datasources/simulated_payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

void main() {
  test('offers cash and a Visa 4242 after its latency', () {
    fakeAsync((async) {
      const source = SimulatedPaymentMethodsRemoteDataSource();
      final methods = <PaymentMethod>[];
      source.fetch().then((r) => methods.addAll(r.map((m) => m.toEntity())));

      async.elapse(const Duration(milliseconds: 299));
      expect(methods, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(methods, const [
        CashPayment(),
        CardPayment(brand: 'Visa', last4: '4242'),
      ]);
    });
  });
}
