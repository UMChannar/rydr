import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

enum CheckoutSubmitStatus { idle, submitting, success, failure }

/// How the rider pays, and the state of the ride request they confirmed.
final class CheckoutState extends Equatable {
  const CheckoutState({
    this.selectedPayment = const CashPayment(),
    this.submitStatus = CheckoutSubmitStatus.idle,
    this.requestedRide,
    this.failure,
  });

  final PaymentMethod selectedPayment;
  final CheckoutSubmitStatus submitStatus;

  /// The ride the last successful confirm created.
  final Ride? requestedRide;
  final Failure? failure;

  bool get isSubmitting => submitStatus == CheckoutSubmitStatus.submitting;

  /// Omitting [failure] clears it.
  CheckoutState copyWith({
    PaymentMethod? selectedPayment,
    CheckoutSubmitStatus? submitStatus,
    Ride? requestedRide,
    Failure? failure,
  }) => CheckoutState(
    selectedPayment: selectedPayment ?? this.selectedPayment,
    submitStatus: submitStatus ?? this.submitStatus,
    requestedRide: requestedRide ?? this.requestedRide,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    selectedPayment,
    submitStatus,
    requestedRide,
    failure,
  ];
}
