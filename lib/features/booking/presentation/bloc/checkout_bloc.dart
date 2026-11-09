import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';

/// Turns a confirmed trip into a ride request. Scoped next to the
/// RideOptionsBloc, which keeps the quotes; this bloc owns how the rider pays
/// and the submit.
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._requestRide) : super(const CheckoutState()) {
    // droppable: taps that arrive while a request is in flight are ignored,
    // so a fast double tap books one ride.
    on<CheckoutConfirmed>(_onConfirmed, transformer: droppable());
  }

  final RequestRide _requestRide;

  Future<void> _onConfirmed(
    CheckoutConfirmed event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(submitStatus: CheckoutSubmitStatus.submitting));
    final result = await _requestRide(
      RideRequest(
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
