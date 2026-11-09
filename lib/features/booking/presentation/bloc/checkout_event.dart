import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();
}

/// The rider area opened, or the rider retried: load the payment methods.
final class CheckoutStarted extends CheckoutEvent {
  const CheckoutStarted();

  @override
  List<Object?> get props => [];
}

/// The rider picked how to pay.
final class PaymentMethodSelected extends CheckoutEvent {
  const PaymentMethodSelected(this.method);

  final PaymentMethod method;

  @override
  List<Object?> get props => [method];
}

/// The requested ride has been opened: forget it, so the submit state cannot
/// open it again. The payment choice stays.
final class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();

  @override
  List<Object?> get props => [];
}

/// The rider tapped Confirm. Carries the trip and fare exactly as the screen
/// showed them, read from the sibling blocs at tap time.
final class CheckoutConfirmed extends CheckoutEvent {
  const CheckoutConfirmed({
    required this.pickup,
    required this.dropoff,
    required this.option,
    required this.route,
  });

  final Place pickup;
  final Place dropoff;
  final RideOption option;
  final TripRoute route;

  @override
  List<Object?> get props => [pickup, dropoff, option, route];
}
