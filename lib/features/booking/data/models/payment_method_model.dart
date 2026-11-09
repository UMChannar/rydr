import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

/// A payment method as stored: `{type: 'cash'}` or
/// `{type: 'card', brand, last4}`, the same shape a ride document uses.
final class PaymentMethodModel extends Equatable {
  const PaymentMethodModel({required this.type, this.brand, this.last4});

  factory PaymentMethodModel.fromEntity(PaymentMethod method) =>
      switch (method) {
        CashPayment() => const PaymentMethodModel(type: cashType),
        CardPayment(:final brand, :final last4) => PaymentMethodModel(
          type: cardType,
          brand: brand,
          last4: last4,
        ),
      };

  /// Throws [ServerException] for a type or card it does not know.
  factory PaymentMethodModel.fromMap(Map<String, Object?> map) {
    final type = map['type'];
    final brand = map['brand'];
    final last4 = map['last4'];
    return switch (type) {
      cashType => const PaymentMethodModel(type: cashType),
      cardType when brand is String && last4 is String => PaymentMethodModel(
        type: cardType,
        brand: brand,
        last4: last4,
      ),
      _ => throw const ServerException('Malformed payment method'),
    };
  }

  static const cashType = 'cash';
  static const cardType = 'card';

  final String type;
  final String? brand;
  final String? last4;

  Map<String, Object?> toMap() => {
    'type': type,
    if (brand != null) 'brand': brand,
    if (last4 != null) 'last4': last4,
  };

  PaymentMethod toEntity() => type == cardType
      ? CardPayment(brand: brand!, last4: last4!)
      : const CashPayment();

  @override
  List<Object?> get props => [type, brand, last4];

  /// Omits the card digits so they never reach logs.
  @override
  String toString() => 'PaymentMethodModel($type)';
}
