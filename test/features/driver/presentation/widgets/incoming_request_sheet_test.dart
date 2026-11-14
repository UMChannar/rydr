import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_motion.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_sheet.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../ride/ride_fixtures.dart';

class _MockIncomingBloc
    extends MockBloc<IncomingRequestEvent, IncomingRequestState>
    implements IncomingRequestBloc {}

void main() {
  late _MockIncomingBloc bloc;

  setUpAll(
    () => registerFallbackValue(const IncomingRequestAccepted(rideId: 'a')),
  );

  IncomingRequestState stateWith({
    int secondsLeft = 15,
    IncomingRequestAction action = IncomingRequestAction.idle,
    bool withRequest = true,
  }) => IncomingRequestState(
    status: IncomingRequestStatus.watching,
    driverId: 'uid-1',
    query: const OpenRideRequestsQuery(
      center: Coordinates(33.7, 73.05),
      rideType: RideType.economy,
    ),
    open: [sampleRide],
    current: withRequest ? sampleRide : null,
    secondsLeft: secondsLeft,
    action: action,
  );

  setUp(() {
    bloc = _MockIncomingBloc();
    when(() => bloc.state).thenReturn(stateWith());
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
    bool pastGuard = true,
  }) async {
    await tester.pumpLocalized(
      BlocProvider<IncomingRequestBloc>.value(
        value: bloc,
        child: const Align(
          alignment: Alignment.bottomCenter,
          child: IncomingRequestSheet(),
        ),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    // Settling would run the clock past the guard.
    if (!pastGuard) return;
    await tester.pumpAndSettle();
    await tester.pump(AppMotion.tapGuard);
  }

  Ride rideNamed(String id) => Ride(
    id: id,
    riderId: sampleRide.riderId,
    status: sampleRide.status,
    pickup: sampleRide.pickup,
    dropoff: sampleRide.dropoff,
    rideType: sampleRide.rideType,
    route: sampleRide.route,
    fare: sampleRide.fare,
    paymentMethod: sampleRide.paymentMethod,
    requestedAt: sampleRide.requestedAt,
  );

  testWidgets('renders the fare, the trip and the route', (tester) async {
    await pump(tester);

    expect(find.text('New request · Economy'), findsOneWidget);
    expect(find.text('Rs 520'), findsOneWidget);
    expect(find.textContaining('Cash ·'), findsOneWidget);
    expect(find.textContaining('trip'), findsOneWidget);
    expect(find.textContaining('Pickup ·'), findsOneWidget);
    expect(find.text('Drop-off'), findsOneWidget);
    expect(find.text(sampleRide.pickup.name), findsOneWidget);
    expect(find.text(sampleRide.dropoff.name), findsOneWidget);
    expect(find.text('Accept ride'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('shows the countdown with a screen reader label', (tester) async {
    when(() => bloc.state).thenReturn(stateWith(secondsLeft: 9));
    await pump(tester);

    expect(find.text('9'), findsOneWidget);
    expect(
      find.bySemanticsLabel('9 seconds left to respond'),
      findsOneWidget,
    );
    final ring = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(ring.value, closeTo(9 / 15, 0.001));
  });

  testWidgets('the countdown label is singular at one second', (tester) async {
    when(() => bloc.state).thenReturn(stateWith(secondsLeft: 1));
    await pump(tester);

    expect(find.bySemanticsLabel('1 second left to respond'), findsOneWidget);
  });

  for (final reduced in [false, true]) {
    testWidgets('the ring ${reduced ? 'jumps' : 'glides'} between seconds', (
      tester,
    ) async {
      if (reduced) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      final states = StreamController<IncomingRequestState>();
      addTearDown(states.close);
      whenListen(bloc, states.stream, initialState: stateWith());
      await pump(tester);

      states.add(stateWith(secondsLeft: 3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final ring = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      if (reduced) {
        expect(ring.value, closeTo(3 / 15, 0.001));
      } else {
        expect(ring.value, greaterThan(3 / 15 + 0.1));
      }
    });
  }

  testWidgets('Accept and Decline dispatch their events', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Accept ride'));
    await tester.tap(find.text('Decline'));

    verify(
      () => bloc.add(const IncomingRequestAccepted(rideId: sampleRideId)),
    ).called(1);
    verify(
      () => bloc.add(const IncomingRequestDeclined(rideId: sampleRideId)),
    ).called(1);
  });

  for (final reduced in [false, true]) {
    final mode = reduced ? 'under reduced motion' : 'with motion';

    void setReduced(WidgetTester tester) {
      if (!reduced) return;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    testWidgets('a request ignores taps until the guard elapses $mode', (
      tester,
    ) async {
      setReduced(tester);
      await pump(tester, pastGuard: false);

      await tester.tap(find.text('Accept ride'), warnIfMissed: false);
      await tester.tap(find.text('Decline'), warnIfMissed: false);
      await tester.pump(AppMotion.tapGuard - const Duration(milliseconds: 1));
      await tester.tap(find.text('Accept ride'), warnIfMissed: false);
      verifyNever(() => bloc.add(any()));

      await tester.pump(const Duration(milliseconds: 1));
      await tester.tap(find.text('Accept ride'));
      verify(
        () => bloc.add(const IncomingRequestAccepted(rideId: sampleRideId)),
      ).called(1);
    });

    testWidgets('a swapped request restarts the guard and gets the tap '
        '$mode', (tester) async {
      setReduced(tester);
      final states = StreamController<IncomingRequestState>();
      addTearDown(states.close);
      whenListen(bloc, states.stream, initialState: stateWith());
      await pump(tester);

      states.add(stateWith().copyWith(current: rideNamed('next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Accept ride').last, warnIfMissed: false);
      await tester.tap(find.text('Decline').last, warnIfMissed: false);
      verifyNever(() => bloc.add(any()));

      await tester.pump(AppMotion.tapGuard);
      await tester.pumpAndSettle();
      expect(find.text('Accept ride'), findsOneWidget);
      await tester.tap(find.text('Accept ride'));
      verify(
        () => bloc.add(const IncomingRequestAccepted(rideId: 'next')),
      ).called(1);
      verifyNever(
        () => bloc.add(const IncomingRequestAccepted(rideId: sampleRideId)),
      );
    });
  }

  testWidgets('Accept shows a spinner and Decline is disabled while '
      'submitting', (tester) async {
    when(
      () => bloc.state,
    ).thenReturn(stateWith(action: IncomingRequestAction.submitting));
    await tester.pumpLocalized(
      BlocProvider<IncomingRequestBloc>.value(
        value: bloc,
        child: const IncomingRequestSheet(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Accept ride'), findsNothing);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
  });

  testWidgets('renders nothing without a request', (tester) async {
    when(() => bloc.state).thenReturn(stateWith(withRequest: false));
    await pump(tester);

    expect(find.text('Accept ride'), findsNothing);
  });

  for (final dark in [false, true]) {
    for (final size in const [Size(360, 640), Size(360, 740)]) {
      testWidgets(
        'no overflow at ${size.width.toInt()}x${size.height.toInt()}, '
        '1.3 text, dark=$dark',
        (tester) async {
          await pump(tester, dark: dark, textScale: 1.3, size: size);

          expect(tester.takeException(), isNull);
          expect(find.text('Accept ride'), findsOneWidget);
        },
      );
    }
  }
}
