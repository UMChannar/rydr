import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/usecases/get_payment_methods.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';

import '../../../auth/auth_fixtures.dart';
import '../../../ride/ride_fixtures.dart';
import '../../booking_fixtures.dart';

class _MockGetPaymentMethods extends Mock implements GetPaymentMethods {}

class _MockRequestRide extends Mock implements RequestRide {}

class _MockWatchAuthState extends Mock implements WatchAuthState {}

void main() {
  late _MockGetPaymentMethods getPaymentMethods;
  late _MockRequestRide requestRide;
  late _MockWatchAuthState watchAuthState;
  const cash = CashPayment();
  const visa = CardPayment(brand: 'Visa', last4: '4242');
  final confirmed = CheckoutConfirmed(
    pickup: centaurus,
    dropoff: faisalMosque,
    option: sampleQuote.optionFor(RideType.economy),
    route: sampleQuote.route,
  );

  setUpAll(() {
    registerFallbackValue(sampleRequest);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    getPaymentMethods = _MockGetPaymentMethods();
    requestRide = _MockRequestRide();
    watchAuthState = _MockWatchAuthState();
    when(
      () => watchAuthState(any()),
    ).thenAnswer((_) => Stream.value(const Ok(testUser)));
    when(
      () => getPaymentMethods(any()),
    ).thenAnswer((_) async => const Ok([cash, visa]));
  });

  CheckoutBloc build() =>
      CheckoutBloc(getPaymentMethods, requestRide, watchAuthState);

  test('starts idle with cash', () {
    expect(build().state, const CheckoutState());
  });

  blocTest<CheckoutBloc, CheckoutState>(
    'started loads the payment methods',
    build: build,
    act: (bloc) => bloc.add(const CheckoutStarted()),
    expect: () => const [
      CheckoutState(methodsStatus: PaymentMethodsStatus.loading),
      CheckoutState(
        paymentMethods: [cash, visa],
        methodsStatus: PaymentMethodsStatus.success,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'a failed load is kept and cash stays selected',
    setUp: () => when(
      () => getPaymentMethods(any()),
    ).thenAnswer((_) async => const Err(NetworkFailure())),
    build: build,
    act: (bloc) => bloc.add(const CheckoutStarted()),
    expect: () => const [
      CheckoutState(methodsStatus: PaymentMethodsStatus.loading),
      CheckoutState(
        methodsStatus: PaymentMethodsStatus.failure,
        methodsFailure: NetworkFailure(),
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'a still-offered selection survives a reload',
    build: build,
    seed: () => const CheckoutState(selectedPayment: visa),
    act: (bloc) => bloc.add(const CheckoutStarted()),
    expect: () => const [
      CheckoutState(
        selectedPayment: visa,
        methodsStatus: PaymentMethodsStatus.loading,
      ),
      CheckoutState(
        paymentMethods: [cash, visa],
        selectedPayment: visa,
        methodsStatus: PaymentMethodsStatus.success,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'a selection that is no longer offered falls back to the first method',
    setUp: () => when(
      () => getPaymentMethods(any()),
    ).thenAnswer((_) async => const Ok([cash])),
    build: build,
    seed: () => const CheckoutState(selectedPayment: visa),
    act: (bloc) => bloc.add(const CheckoutStarted()),
    expect: () => const [
      CheckoutState(
        selectedPayment: visa,
        methodsStatus: PaymentMethodsStatus.loading,
      ),
      CheckoutState(
        paymentMethods: [cash],
        methodsStatus: PaymentMethodsStatus.success,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'an empty list falls back to cash',
    setUp: () => when(
      () => getPaymentMethods(any()),
    ).thenAnswer((_) async => const Ok([])),
    build: build,
    seed: () => const CheckoutState(selectedPayment: visa),
    act: (bloc) => bloc.add(const CheckoutStarted()),
    expect: () => const [
      CheckoutState(
        selectedPayment: visa,
        methodsStatus: PaymentMethodsStatus.loading,
      ),
      CheckoutState(
        paymentMethods: [],
        methodsStatus: PaymentMethodsStatus.success,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'selecting a method updates the choice',
    build: build,
    act: (bloc) => bloc.add(const PaymentMethodSelected(visa)),
    expect: () => const [CheckoutState(selectedPayment: visa)],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'selecting is ignored while a ride is being requested',
    build: build,
    seed: () =>
        const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
    act: (bloc) => bloc.add(const PaymentMethodSelected(visa)),
    expect: () => const <CheckoutState>[],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'confirm requests the ride shown, in cash, and keeps it',
    setUp: () =>
        when(() => requestRide(any())).thenAnswer((_) async => Ok(sampleRide)),
    build: build,
    act: (bloc) => bloc.add(confirmed),
    expect: () => [
      const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.success,
        requestedRide: sampleRide,
      ),
    ],
    verify: (_) => verify(() => requestRide(sampleRequest)).called(1),
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'confirm sends the selected card with the request',
    setUp: () =>
        when(() => requestRide(any())).thenAnswer((_) async => Ok(sampleRide)),
    build: build,
    seed: () => const CheckoutState(selectedPayment: visa),
    act: (bloc) => bloc.add(confirmed),
    verify: (_) {
      final request =
          verify(() => requestRide(captureAny())).captured.single
              as RideRequest;
      expect(request.paymentMethod, visa);
    },
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'the request carries the signed-in user as the rider',
    setUp: () =>
        when(() => requestRide(any())).thenAnswer((_) async => Ok(sampleRide)),
    build: build,
    act: (bloc) => bloc.add(confirmed),
    verify: (_) {
      final request =
          verify(() => requestRide(captureAny())).captured.single
              as RideRequest;
      expect(request.riderId, testUser.uid);
    },
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'no signed-in user fails without requesting a ride',
    setUp: () => when(
      () => watchAuthState(any()),
    ).thenAnswer((_) => Stream.value(const Ok(null))),
    build: build,
    act: (bloc) => bloc.add(confirmed),
    expect: () => const [
      CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.failure,
        failure: AuthFailure(),
      ),
    ],
    verify: (_) => verifyNever(() => requestRide(any())),
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'an auth error fails without requesting a ride',
    setUp: () => when(
      () => watchAuthState(any()),
    ).thenAnswer((_) => Stream.value(const Err(NetworkFailure()))),
    build: build,
    act: (bloc) => bloc.add(confirmed),
    expect: () => const [
      CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
    verify: (_) => verifyNever(() => requestRide(any())),
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'a failure is kept for the snackbar',
    setUp: () => when(
      () => requestRide(any()),
    ).thenAnswer((_) async => const Err(NetworkFailure())),
    build: build,
    act: (bloc) => bloc.add(confirmed),
    expect: () => const [
      CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'confirming again after a failure clears it and retries',
    setUp: () =>
        when(() => requestRide(any())).thenAnswer((_) async => Ok(sampleRide)),
    build: build,
    seed: () => const CheckoutState(
      submitStatus: CheckoutSubmitStatus.failure,
      failure: NetworkFailure(),
    ),
    act: (bloc) => bloc.add(confirmed),
    expect: () => [
      const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.success,
        requestedRide: sampleRide,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'reset forgets the ride and keeps the payment choice',
    build: build,
    seed: () => CheckoutState(
      paymentMethods: const [cash, visa],
      methodsStatus: PaymentMethodsStatus.success,
      selectedPayment: visa,
      submitStatus: CheckoutSubmitStatus.success,
      requestedRide: sampleRide,
    ),
    act: (bloc) => bloc.add(const CheckoutReset()),
    expect: () => const [
      CheckoutState(
        paymentMethods: [cash, visa],
        methodsStatus: PaymentMethodsStatus.success,
        selectedPayment: visa,
      ),
    ],
  );

  blocTest<CheckoutBloc, CheckoutState>(
    'a double tap books one ride',
    setUp: () {
      final pending = Completer<Result<Ride>>();
      when(() => requestRide(any())).thenAnswer((_) => pending.future);
      Future<void>.delayed(
        const Duration(milliseconds: 10),
        () => pending.complete(Ok(sampleRide)),
      );
    },
    build: build,
    act: (bloc) => bloc
      ..add(confirmed)
      ..add(confirmed),
    wait: const Duration(milliseconds: 20),
    expect: () => [
      const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      CheckoutState(
        submitStatus: CheckoutSubmitStatus.success,
        requestedRide: sampleRide,
      ),
    ],
    verify: (_) => verify(() => requestRide(any())).called(1),
  );
}
