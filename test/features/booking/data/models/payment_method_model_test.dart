import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/data/models/payment_method_model.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

void main() {
  const visa = CardPayment(brand: 'Visa', last4: '4242');

  test('reads cash', () {
    final model = PaymentMethodModel.fromMap(const {'type': 'cash'});
    expect(model.toEntity(), const CashPayment());
  });

  test('reads a card', () {
    final model = PaymentMethodModel.fromMap(const {
      'type': 'card',
      'brand': 'Visa',
      'last4': '4242',
    });
    expect(model.toEntity(), visa);
  });

  test('cash omits the card fields', () {
    final map = PaymentMethodModel.fromEntity(const CashPayment()).toMap();
    expect(map, {'type': 'cash'});
  });

  test('a card round-trips through a map', () {
    final map = PaymentMethodModel.fromEntity(visa).toMap();
    expect(PaymentMethodModel.fromMap(map).toEntity(), visa);
  });

  for (final bad in <Map<String, Object?>>[
    {'type': 'crypto'},
    {'type': 'card', 'brand': 'Visa'},
    {'type': 'card', 'brand': 7, 'last4': '4242'},
    <String, Object?>{},
  ]) {
    test('rejects $bad', () {
      expect(
        () => PaymentMethodModel.fromMap(bad),
        throwsA(isA<ServerException>()),
      );
    });
  }

  test('toString does not show the card digits', () {
    expect(
      PaymentMethodModel.fromEntity(visa).toString(),
      isNot(contains('4242')),
    );
  });
}
