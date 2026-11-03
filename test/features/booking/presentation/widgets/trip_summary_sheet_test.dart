import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_sheet.dart';

import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

class _MockBooking extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

void main() {
  late _MockBooking booking;
  const resolved = Place(
    id: BookingBloc.currentPlaceId,
    name: 'Kohsar Market',
    address: '',
    coordinates: Coordinates(33.7, 73.05),
  );

  setUpAll(() => registerFallbackValue(const BookingCleared()));

  setUp(() {
    booking = _MockBooking();
    when(() => booking.state).thenReturn(
      const BookingState(pickup: resolved, dropoff: centaurus),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    BlocProvider<BookingBloc>.value(
      value: booking,
      child: const Scaffold(body: Align(child: TripSummarySheet())),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('shows the current location with its address and the drop-off', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Your trip'), findsOneWidget);
    expect(find.text('Current location'), findsOneWidget);
    expect(find.text('Kohsar Market'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Jinnah Avenue, F-8/4'), findsOneWidget);
    expect(find.textContaining('arrive in the next update'), findsOneWidget);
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
      wrap: (child) => BlocProvider<BookingBloc>.value(
        value: booking,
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
}
