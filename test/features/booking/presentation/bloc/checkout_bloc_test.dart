import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';

import '../../../ride/ride_fixtures.dart';
import '../../booking_fixtures.dart';

class _MockRequestRide extends Mock implements RequestRide {}

void main() {
  late _MockRequestRide requestRide;
  final confirmed = CheckoutConfirmed(
    pickup: centaurus,
    dropoff: faisalMosque,
    option: sampleQuote.optionFor(RideType.economy),
    route: sampleQuote.route,
  );

  setUpAll(() => registerFallbackValue(sampleRequest));
  setUp(() => requestRide = _MockRequestRide());

  test('starts idle with cash', () {
    expect(CheckoutBloc(requestRide).state, const CheckoutState());
  });

  blocTest<CheckoutBloc, CheckoutState>(
    'confirm requests the ride shown, in cash, and keeps it',
    setUp: () =>
        when(() => requestRide(any())).thenAnswer((_) async => Ok(sampleRide)),
    build: () => CheckoutBloc(requestRide),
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
    'a failure is kept for the snackbar',
    setUp: () => when(
      () => requestRide(any()),
    ).thenAnswer((_) async => const Err(NetworkFailure())),
    build: () => CheckoutBloc(requestRide),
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
    build: () => CheckoutBloc(requestRide),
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
    'a double tap books one ride',
    setUp: () {
      final pending = Completer<Result<Ride>>();
      when(() => requestRide(any())).thenAnswer((_) => pending.future);
      Future<void>.delayed(
        const Duration(milliseconds: 10),
        () => pending.complete(Ok(sampleRide)),
      );
    },
    build: () => CheckoutBloc(requestRide),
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
