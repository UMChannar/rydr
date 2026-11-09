import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

enum CheckoutSubmitStatus { idle, submitting, success, failure }

enum PaymentMethodsStatus { initial, loading, success, failure }

/// How the rider pays, and the state of the ride request they confirmed.
final class CheckoutState extends Equatable {
  const CheckoutState({
    this.paymentMethods = const [CashPayment()],
    this.methodsStatus = PaymentMethodsStatus.initial,
    this.methodsFailure,
    this.selectedPayment = const CashPayment(),
    this.submitStatus = CheckoutSubmitStatus.idle,
    this.requestedRide,
    this.failure,
  });

  /// What the picker offers. Cash is there before the list loads, so the
  /// rider can always confirm.
  final List<PaymentMethod> paymentMethods;
  final PaymentMethodsStatus methodsStatus;

  /// Why the list could not load; only set while [methodsStatus] is failure.
  final Failure? methodsFailure;
  final PaymentMethod selectedPayment;
  final CheckoutSubmitStatus submitStatus;

  /// The ride the last successful confirm created.
  final Ride? requestedRide;

  /// Why the last confirm failed.
  final Failure? failure;

  bool get isSubmitting => submitStatus == CheckoutSubmitStatus.submitting;

  /// Omitting [failure] clears it. [methodsFailure] is replaced (cleared when
  /// omitted) only when [methodsStatus] is given, and kept otherwise.
  CheckoutState copyWith({
    List<PaymentMethod>? paymentMethods,
    PaymentMethodsStatus? methodsStatus,
    Failure? methodsFailure,
    PaymentMethod? selectedPayment,
    CheckoutSubmitStatus? submitStatus,
    Ride? requestedRide,
    Failure? failure,
  }) => CheckoutState(
    paymentMethods: paymentMethods ?? this.paymentMethods,
    methodsStatus: methodsStatus ?? this.methodsStatus,
    methodsFailure: methodsStatus == null
        ? this.methodsFailure
        : methodsFailure,
    selectedPayment: selectedPayment ?? this.selectedPayment,
    submitStatus: submitStatus ?? this.submitStatus,
    requestedRide: requestedRide ?? this.requestedRide,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    paymentMethods,
    methodsStatus,
    methodsFailure,
    selectedPayment,
    submitStatus,
    requestedRide,
    failure,
  ];
}
