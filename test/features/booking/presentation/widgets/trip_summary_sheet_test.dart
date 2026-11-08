import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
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
  const resolved = Place(
    id: BookingBloc.currentPlaceId,
    name: 'Kohsar Market',
    address: '',
    coordinates: Coordinates(33.7, 73.05),
  );

  setUpAll(() {
    registerFallbackValue(const BookingCleared());
    registerFallbackValue(const RideOptionsRetried());
  });

  setUp(() {
    booking = _MockBooking();
    rideOptions = MockRideOptionsBloc();
    when(() => rideOptions.state).thenReturn(const RideOptionsState());
    when(() => booking.state).thenReturn(
      const BookingState(pickup: resolved, dropoff: centaurus),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    MultiBlocProvider(
      providers: [
        BlocProvider<BookingBloc>.value(value: booking),
        BlocProvider<RideOptionsBloc>.value(value: rideOptions),
      ],
      child: const Scaffold(body: Align(child: TripSummarySheet())),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('shows the current location with its address and the drop-off', (
    tester,
  ) async {
    await pump(tester);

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
    await pump(tester);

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
    await pump(tester);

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
    await pump(tester);

    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('Current location'), findsNothing);
  });

  testWidgets('no pickup asks to choose one', (tester) async {
    when(() => booking.state).thenReturn(
      const BookingState(dropoff: centaurus),
    );
    await pump(tester);

    expect(find.text('Choose pickup'), findsOneWidget);
  });

  testWidgets('the close button clears the trip', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Clear trip'));

    verify(() => booking.add(const BookingCleared())).called(1);
  });

  testWidgets('tapping a row opens the search for that end', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Align(child: TripSummarySheet()),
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
        ],
        child: child,
      ),
    );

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
      await pump(tester);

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
      await pump(tester);

      await tester.ensureVisible(find.text('Comfort'));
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
      await pump(tester);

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

    testWidgets('the CTA says what comes next', (tester) async {
      stub(success());
      await pump(tester);

      await tester.tap(find.text('Confirm Economy · Rs 520'));
      await tester.pump();

      expect(
        find.text('Requesting a ride arrives in the next update.'),
        findsOneWidget,
      );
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
        await pump(tester);

        expect(find.text('Economy'), findsOneWidget);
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

    for (final dark in const [false, true]) {
      for (final status in const [
        RideOptionsStatus.loading,
        RideOptionsStatus.success,
        RideOptionsStatus.failure,
      ]) {
        testWidgets('no overflow at 360dp and 1.3 text, ${status.name}, '
            'dark=$dark', (tester) async {
          stub(
            RideOptionsState(
              status: status,
              quote: status == _success ? sampleQuote : null,
              failure: status == RideOptionsStatus.failure
                  ? const NetworkFailure()
                  : null,
            ),
          );
          await pump(tester, dark: dark, textScale: 1.3);

          expect(tester.takeException(), isNull);
          expect(find.byType(FilledButton), findsOneWidget);
          final button = tester.getRect(find.byType(FilledButton));
          expect(button.bottom, lessThanOrEqualTo(740));
        });
      }
    }
  });
}
