import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_option_card.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_header.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_sheet.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

class _MockBooking extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

const _success = RideOptionsStatus.success;

void main() {
  late _MockBooking booking;
  late MockRideOptionsBloc rideOptions;
  late MockCheckoutBloc checkout;
  const resolved = Place(
    id: BookingBloc.currentPlaceId,
    name: 'Kohsar Market',
    address: '',
    coordinates: Coordinates(33.7, 73.05),
  );

  setUpAll(() {
    registerFallbackValue(const BookingCleared());
    registerFallbackValue(const RideOptionsRetried());
    registerFallbackValue(
      CheckoutConfirmed(
        pickup: centaurus,
        dropoff: faisalMosque,
        option: sampleQuote.options.first,
        route: sampleQuote.route,
      ),
    );
  });

  setUp(() {
    booking = _MockBooking();
    rideOptions = MockRideOptionsBloc();
    when(() => rideOptions.state).thenReturn(const RideOptionsState());
    checkout = MockCheckoutBloc();
    when(() => checkout.state).thenReturn(const CheckoutState());
    when(() => booking.state).thenReturn(
      const BookingState(pickup: resolved, dropoff: centaurus),
    );
  });

  /// Lets the sheet measure itself and finish its animations. A progress bar
  /// animates forever, so this cannot wait for the frames to run out.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
    bool expand = false,
  }) async {
    final controller = DraggableScrollableController();
    addTearDown(controller.dispose);
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<BookingBloc>.value(value: booking),
          BlocProvider<RideOptionsBloc>.value(value: rideOptions),
          BlocProvider<CheckoutBloc>.value(value: checkout),
        ],
        child: Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              TripSummarySheet(
                controller: controller,
                topReserved: AppSizes.fitTopInset,
              ),
            ],
          ),
        ),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    await settle(tester);
    if (expand) {
      await tester.tap(find.byType(TripSheetHeader));
      await settle(tester);
    }
  }

  testWidgets('shows the current location with its address and the drop-off', (
    tester,
  ) async {
    await pump(tester, expand: true);

    expect(find.text('Choose a ride'), findsOneWidget);
    expect(find.text('Current location'), findsOneWidget);
    expect(find.text('Kohsar Market'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Jinnah Avenue, F-8/4'), findsOneWidget);
  });

  testWidgets('shows Finding address while the current address is unresolved', (
    tester,
  ) async {
    when(() => booking.state).thenReturn(
      const BookingState(
        pickup: Place(
          id: BookingBloc.currentPlaceId,
          name: '',
          address: '',
          coordinates: Coordinates(33.7, 73.05),
        ),
        pickupAddressStatus: PickupAddressStatus.resolving,
        dropoff: centaurus,
      ),
    );
    await pump(tester, expand: true);

    expect(find.text('Current location'), findsOneWidget);
    expect(find.text('Finding address…'), findsOneWidget);
    expect(find.text('Address unavailable'), findsNothing);
  });

  testWidgets('shows Address unavailable after a failed lookup', (
    tester,
  ) async {
    when(() => booking.state).thenReturn(
      const BookingState(
        pickup: Place(
          id: BookingBloc.currentPlaceId,
          name: '',
          address: '',
          coordinates: Coordinates(33.7, 73.05),
        ),
        pickupAddressStatus: PickupAddressStatus.failed,
        dropoff: centaurus,
      ),
    );
    await pump(tester, expand: true);

    expect(find.text('Address unavailable'), findsOneWidget);
    expect(find.text('Finding address…'), findsNothing);
  });

  testWidgets('a chosen pickup shows its name and address', (tester) async {
    when(() => booking.state).thenReturn(
      const BookingState(
        pickup: faisalMosque,
        pickupSource: PickupSource.chosen,
        dropoff: centaurus,
      ),
    );
    await pump(tester, expand: true);

    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('Current location'), findsNothing);
  });

  testWidgets('no pickup asks to choose one', (tester) async {
    when(() => booking.state).thenReturn(
      const BookingState(dropoff: centaurus),
    );
    await pump(tester, expand: true);

    expect(find.text('Choose pickup'), findsOneWidget);
  });

  testWidgets('the close button clears the trip', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Clear trip'));

    verify(() => booking.add(const BookingCleared())).called(1);
  });

  testWidgets('tapping a row opens the search for that end', (tester) async {
    final sheetController = DraggableScrollableController();
    addTearDown(sheetController.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                TripSummarySheet(
                  controller: sheetController,
                  topReserved: AppSizes.fitTopInset,
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/rider/search/:target',
          builder: (_, state) =>
              Scaffold(body: Text('search ${state.pathParameters['target']}')),
        ),
      ],
    );
    await tester.pumpLocalizedRouter(
      router,
      wrap: (child) => MultiBlocProvider(
        providers: [
          BlocProvider<BookingBloc>.value(value: booking),
          BlocProvider<RideOptionsBloc>.value(value: rideOptions),
          BlocProvider<CheckoutBloc>.value(value: checkout),
        ],
        child: child,
      ),
    );
    await settle(tester);
    await tester.tap(find.byType(TripSheetHeader));
    await settle(tester);

    await tester.tap(find.text('Centaurus Mall'));
    await tester.pumpAndSettle();
    expect(find.text('search dropoff'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Current location'));
    await tester.pumpAndSettle();
    expect(find.text('search pickup'), findsOneWidget);
  });

  testWidgets('no overflow in dark mode at 360dp and 1.3 text scale', (
    tester,
  ) async {
    await pump(tester, dark: true, textScale: 1.3);

    expect(tester.takeException(), isNull);
  });

  group('collapsed height', () {
    final failure = const RideOptionsState(
      status: RideOptionsStatus.failure,
      failure: NetworkFailure(),
    );
    final loading = const RideOptionsState(status: RideOptionsStatus.loading);
    final tooClose = const RideOptionsState(
      status: RideOptionsStatus.empty,
      emptyReason: RideOptionsEmptyReason.tooClose,
    );
    final success = RideOptionsState(status: _success, quote: sampleQuote);

    Future<
      (
        DraggableScrollableController,
        List<double>,
        StreamController<RideOptionsState>,
      )
    >
    mount(WidgetTester tester, RideOptionsState initial) async {
      final controller = DraggableScrollableController();
      final emissions = StreamController<RideOptionsState>();
      final heights = <double>[];
      addTearDown(controller.dispose);
      addTearDown(emissions.close);
      whenListen(rideOptions, emissions.stream, initialState: initial);
      await tester.pumpLocalized(
        MultiBlocProvider(
          providers: [
            BlocProvider<BookingBloc>.value(value: booking),
            BlocProvider<RideOptionsBloc>.value(value: rideOptions),
            BlocProvider<CheckoutBloc>.value(value: checkout),
          ],
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                TripSummarySheet(
                  controller: controller,
                  topReserved: AppSizes.fitTopInset,
                  onCollapsedHeightChanged: heights.add,
                ),
              ],
            ),
          ),
        ),
      );
      await settle(tester);
      return (controller, heights, emissions);
    }

    testWidgets('is first reported with the measured value', (tester) async {
      final (_, heights, _) = await mount(tester, failure);

      expect(heights, hasLength(1));
      expect(heights.single, isNot(AppSizes.tripSheetCollapsedFallback * 740));
    });

    final pairs = <(String, RideOptionsState, RideOptionsState)>[
      ('failure to loading', failure, loading),
      ('too close to success', tooClose, success),
      ('success to failure', success, failure),
    ];
    for (final (name, from, to) in pairs) {
      testWidgets('collapsing after $name rests at the reported height', (
        tester,
      ) async {
        final (controller, heights, emissions) = await mount(tester, from);
        await tester.tap(find.byType(TripSheetHeader));
        await settle(tester);

        when(() => rideOptions.state).thenReturn(to);
        emissions.add(to);
        await settle(tester);
        await tester.tap(find.byType(TripSheetHeader));
        await settle(tester);

        expect(controller.pixels, closeTo(heights.last, 1));
      });
    }

    testWidgets('a shrinking collapsed height never interrupts a drag', (
      tester,
    ) async {
      final (controller, _, emissions) = await mount(tester, failure);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(TripSheetHeader)),
      );
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      final afterFirst = controller.pixels;

      when(() => rideOptions.state).thenReturn(loading);
      emissions.add(loading);
      await tester.pump();
      await tester.pump();
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();

      expect(controller.pixels, greaterThan(afterFirst));
      await gesture.up();
      await settle(tester);
    });
  });

  group('ride options', () {
    void stub(RideOptionsState state) =>
        when(() => rideOptions.state).thenReturn(state);

    RideOptionsState success({RideType selected = RideType.economy}) =>
        RideOptionsState(
          status: _success,
          quote: sampleQuote,
          selectedType: selected,
        );

    testWidgets('asks for a pickup before there is a trip to price', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Choose a pickup to see ride options.'), findsOneWidget);
      expect(find.text('Confirm ride'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('loading shows the skeleton and a disabled button', (
      tester,
    ) async {
      stub(const RideOptionsState(status: RideOptionsStatus.loading));
      await pump(tester);

      expect(find.bySemanticsLabel('Loading ride options'), findsOneWidget);
      expect(find.textContaining('Rs'), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('success shows the route stats, three fares and the CTA', (
      tester,
    ) async {
      stub(success());
      await pump(tester, expand: true);

      expect(find.text('6.4 km · 18 min'), findsOneWidget);
      final arrival = DateFormat.jm(
        'en',
      ).format(DateTime.utc(2026, 11, 8, 14, 22).toLocal());
      expect(find.text('Arrive by $arrival'), findsOneWidget);
      expect(find.text('Bike'), findsOneWidget);
      expect(find.text('Economy'), findsOneWidget);
      expect(find.text('Comfort'), findsOneWidget);
      expect(find.text('1 seat'), findsOneWidget);
      expect(find.text('4 seats'), findsNWidgets(2));
      expect(find.text('Rs 240'), findsOneWidget);
      expect(find.text('Rs 520'), findsOneWidget);
      expect(find.text('Rs 1,250'), findsOneWidget);
      expect(find.text('No drivers nearby'), findsOneWidget);
      expect(find.text('4 min away'), findsOneWidget);
      expect(find.text('6 min away · newer cars'), findsOneWidget);
      expect(find.text('Confirm Economy · Rs 520'), findsOneWidget);
    });

    testWidgets('a type without drivers hides the arrival time', (
      tester,
    ) async {
      stub(success(selected: RideType.bike));
      await pump(tester);

      expect(find.textContaining('Arrive by'), findsNothing);
      expect(find.text('Confirm Bike · Rs 240'), findsOneWidget);
    });

    testWidgets('tapping a card selects its ride type', (tester) async {
      stub(success());
      await pump(tester, expand: true);

      await tester.ensureVisible(find.text('Comfort'));
      await settle(tester);
      await tester.tap(find.text('Comfort'));

      verify(
        () => rideOptions.add(const RideOptionsTypeSelected(RideType.comfort)),
      ).called(1);
    });

    testWidgets('the selected card is exposed as a checked radio', (
      tester,
    ) async {
      stub(success());
      final handle = tester.ensureSemantics();
      await pump(tester, expand: true);

      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Economy, 4 seats'))),
        matchesSemantics(
          label: 'Economy, 4 seats, 4 min away, Rs 520',
          isButton: true,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
          isFocusable: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('confirm sends the trip and the selected fare to checkout', (
      tester,
    ) async {
      stub(success());
      await pump(tester);

      await tester.tap(find.text('Confirm Economy · Rs 520'));
      await tester.pump();

      verify(
        () => checkout.add(
          CheckoutConfirmed(
            pickup: resolved,
            dropoff: centaurus,
            option: sampleQuote.optionFor(RideType.economy),
            route: sampleQuote.route,
          ),
        ),
      ).called(1);
    });

    testWidgets('confirm is disabled while a newer quote loads', (
      tester,
    ) async {
      stub(
        RideOptionsState(
          status: RideOptionsStatus.loading,
          quote: sampleQuote,
        ),
      );
      await pump(tester);

      await tester.tap(find.text('Confirm ride'));
      await tester.pump();

      verifyNever(() => checkout.add(any()));
    });

    testWidgets('confirm shows a spinner while the ride is requested', (
      tester,
    ) async {
      stub(success());
      when(() => checkout.state).thenReturn(
        const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
      );
      await pump(tester);

      expect(find.text('Confirm Economy · Rs 520'), findsNothing);
      expect(find.bySemanticsLabel('Loading'), findsWidgets);
    });

    testWidgets('a failed request shows its message', (tester) async {
      stub(success());
      whenListen(
        checkout,
        Stream.fromIterable(const [
          CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
          CheckoutState(
            submitStatus: CheckoutSubmitStatus.failure,
            failure: NetworkFailure(),
          ),
        ]),
        initialState: const CheckoutState(),
      );
      await pump(tester);

      expect(
        find.text(
          'No internet connection. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Confirm Economy · Rs 520'), findsOneWidget);
    });

    testWidgets('no route shows a message', (tester) async {
      stub(const RideOptionsState(status: RideOptionsStatus.empty));
      await pump(tester);

      expect(
        find.text(
          "We couldn't find a route for this trip. Try a different pickup or "
          'drop-off.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('collapsed shows only the selected card and the CTA', (
      tester,
    ) async {
      stub(success());
      await pump(tester);

      expect(find.byType(RideOptionCard), findsOneWidget);
      expect(find.text('Economy'), findsOneWidget);
      expect(find.text('Comfort'), findsNothing);
      expect(find.text('Choose a ride'), findsNothing);
      expect(find.text('6.4 km · 18 min'), findsOneWidget);
      expect(find.text('Confirm Economy · Rs 520'), findsOneWidget);
    });

    testWidgets('tapping the collapsed card opens the full list', (
      tester,
    ) async {
      stub(success());
      await pump(tester);

      await tester.tap(find.text('Economy'));
      await settle(tester);

      expect(find.byType(RideOptionCard), findsNWidgets(3));
    });

    testWidgets('the handle toggles the sheet and its label follows', (
      tester,
    ) async {
      stub(success());
      final handle = tester.ensureSemantics();
      await pump(tester);

      expect(
        find.bySemanticsLabel('Show trip details and all rides'),
        findsOneWidget,
      );
      await tester.tap(find.byType(TripSheetHeader));
      await settle(tester);
      expect(find.bySemanticsLabel('Collapse trip details'), findsOneWidget);
      expect(find.byType(RideOptionCard), findsNWidgets(3));

      await tester.tap(find.byType(TripSheetHeader));
      await settle(tester);
      expect(
        find.bySemanticsLabel('Show trip details and all rides'),
        findsOneWidget,
      );
      expect(find.byType(RideOptionCard), findsOneWidget);
      handle.dispose();
    });

    testWidgets('reduced motion expands the sheet without animating', (
      tester,
    ) async {
      stub(success());
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester);

      await tester.tap(find.byType(TripSheetHeader));
      await tester.pump();
      await tester.pump();

      expect(find.byType(RideOptionCard), findsNWidgets(3));
    });

    testWidgets('dragging the sheet up expands it', (tester) async {
      stub(success());
      await pump(tester);

      await tester.drag(find.byType(TripSheetHeader), const Offset(0, -400));
      await settle(tester);

      expect(find.byType(RideOptionCard), findsNWidgets(3));
    });

    testWidgets('a too-close trip says so and has no retry', (tester) async {
      stub(
        const RideOptionsState(
          status: RideOptionsStatus.empty,
          emptyReason: RideOptionsEmptyReason.tooClose,
        ),
      );
      await pump(tester);

      expect(
        find.text(
          'Pickup and drop-off are too close for a ride. Choose a drop-off '
          'farther away.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets(
      'refreshing keeps the cards, shows progress, disables the CTA',
      (
        tester,
      ) async {
        stub(
          RideOptionsState(
            status: RideOptionsStatus.loading,
            quote: sampleQuote,
          ),
        );
        await pump(tester, expand: true);

        expect(find.byType(RideOptionCard), findsNWidgets(3));
        expect(find.text('Rs 520'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
      },
    );

    testWidgets('a failure shows its message and retries', (tester) async {
      stub(
        const RideOptionsState(
          status: RideOptionsStatus.failure,
          failure: NetworkFailure(),
        ),
      );
      await pump(tester);

      expect(find.text(const NetworkFailure().message), findsOneWidget);
      await tester.tap(find.text('Try again'));

      verify(() => rideOptions.add(const RideOptionsRetried())).called(1);
    });

    final states = <String, RideOptionsState>{
      'initial': const RideOptionsState(),
      'loading': const RideOptionsState(status: RideOptionsStatus.loading),
      'success': RideOptionsState(status: _success, quote: sampleQuote),
      'refreshing': RideOptionsState(
        status: RideOptionsStatus.loading,
        quote: sampleQuote,
      ),
      'no route': const RideOptionsState(
        status: RideOptionsStatus.empty,
        emptyReason: RideOptionsEmptyReason.noRoute,
      ),
      'too close': const RideOptionsState(
        status: RideOptionsStatus.empty,
        emptyReason: RideOptionsEmptyReason.tooClose,
      ),
      'failure': const RideOptionsState(
        status: RideOptionsStatus.failure,
        failure: NetworkFailure(),
      ),
    };
    for (final size in const [Size(360, 640), Size(360, 740)]) {
      for (final dark in const [false, true]) {
        for (final expanded in const [false, true]) {
          for (final entry in states.entries) {
            testWidgets('no overflow at ${size.width.toInt()}x'
                '${size.height.toInt()}, 1.3 text, ${entry.key}, '
                '${expanded ? 'expanded' : 'collapsed'}, dark=$dark', (
              tester,
            ) async {
              stub(entry.value);
              await pump(
                tester,
                size: size,
                dark: dark,
                textScale: 1.3,
                expand: expanded,
              );

              expect(tester.takeException(), isNull);
              expect(find.byType(FilledButton), findsOneWidget);
              final button = tester.getRect(find.byType(FilledButton));
              expect(button.bottom, lessThanOrEqualTo(size.height));
              expect(button.top, greaterThanOrEqualTo(0));
            });
          }
        }
      }
    }
  });
}
