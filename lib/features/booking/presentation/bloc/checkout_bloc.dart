import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/usecases/get_payment_methods.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';

/// Turns a confirmed trip into a ride request. Scoped next to the
/// RideOptionsBloc, which keeps the quotes; this bloc owns how the rider pays
/// and the submit.
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._getPaymentMethods, this._requestRide, this._watchAuthState)
    : super(const CheckoutState()) {
    // restartable: a retry replaces a load still in flight.
    on<CheckoutStarted>(_onStarted, transformer: restartable());
    on<PaymentMethodSelected>(_onPaymentSelected);
    on<CheckoutReset>(_onReset);
    // droppable: taps that arrive while a request is in flight are ignored,
    // so a fast double tap books one ride.
    on<CheckoutConfirmed>(_onConfirmed, transformer: droppable());
  }

  final GetPaymentMethods _getPaymentMethods;
  final RequestRide _requestRide;

  /// Auth's domain use case: the signed-in user, without booking reaching
  /// into auth's data or presentation layers.
  final WatchAuthState _watchAuthState;

  Future<void> _onStarted(
    CheckoutStarted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(methodsStatus: PaymentMethodsStatus.loading));
    final result = await _getPaymentMethods(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        paymentMethods: value,
        methodsStatus: PaymentMethodsStatus.success,
        // A choice that is no longer offered falls back to the first method.
        selectedPayment: value.contains(state.selectedPayment)
            ? state.selectedPayment
            : value.firstOrNull ?? const CashPayment(),
      ),
      Err(:final failure) => state.copyWith(
        methodsStatus: PaymentMethodsStatus.failure,
        methodsFailure: failure,
      ),
    });
  }

  void _onPaymentSelected(
    PaymentMethodSelected event,
    Emitter<CheckoutState> emit,
  ) {
    // The request in flight already carries the old choice.
    if (state.isSubmitting) return;
    emit(state.copyWith(selectedPayment: event.method));
  }

  void _onReset(CheckoutReset event, Emitter<CheckoutState> emit) {
    // Built anew: copyWith cannot clear requestedRide.
    emit(
      CheckoutState(
        paymentMethods: state.paymentMethods,
        methodsStatus: state.methodsStatus,
        methodsFailure: state.methodsFailure,
        selectedPayment: state.selectedPayment,
      ),
    );
  }

  Future<void> _onConfirmed(
    CheckoutConfirmed event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(submitStatus: CheckoutSubmitStatus.submitting));
    // The stream emits the current user as soon as it is listened to.
    final auth = await _watchAuthState(const NoParams()).first;
    final rider = switch (auth) {
      Ok(:final value) => value,
      Err() => null,
    };
    if (rider == null) {
      emit(
        state.copyWith(
          submitStatus: CheckoutSubmitStatus.failure,
          failure: switch (auth) {
            Err(:final failure) => failure,
            Ok() => const AuthFailure(),
          },
        ),
      );
      return;
    }
    final result = await _requestRide(
      RideRequest(
        riderId: rider.uid,
        pickup: event.pickup,
        dropoff: event.dropoff,
        rideType: event.option.type,
        route: event.route,
        fare: event.option.fare,
        paymentMethod: state.selectedPayment,
      ),
    );
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        submitStatus: CheckoutSubmitStatus.success,
        requestedRide: value,
      ),
      Err(:final failure) => state.copyWith(
        submitStatus: CheckoutSubmitStatus.failure,
        failure: failure,
      ),
    });
  }
}
