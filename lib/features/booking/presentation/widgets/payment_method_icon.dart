import 'package:flutter/material.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

/// The icon of a payment method on the payment row and picker.
extension PaymentMethodIcon on PaymentMethod {
  IconData get icon => switch (this) {
    CashPayment() => Icons.payments_outlined,
    CardPayment() => Icons.credit_card,
  };
}
