import 'package:equatable/equatable.dart';

/// How the rider pays for a ride. Booking chooses it; a ride only stores it.
sealed class PaymentMethod extends Equatable {
  const PaymentMethod();
}

/// Paid to the driver at the end of the trip.
final class CashPayment extends PaymentMethod {
  const CashPayment();

  @override
  List<Object?> get props => [];
}

/// A saved card, known only by its brand and last four digits.
final class CardPayment extends PaymentMethod {
  const CardPayment({required this.brand, required this.last4});

  final String brand;
  final String last4;

  @override
  List<Object?> get props => [brand, last4];

  /// Omits the digits so a card never reaches logs.
  @override
  String toString() => 'CardPayment(redacted)';
}
