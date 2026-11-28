import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_state.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trips_skeleton.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trips_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../earnings/earnings_fixtures.dart';

class _MockBloc extends MockBloc<DriverTripsEvent, DriverTripsState>
    implements DriverTripsBloc {}

void main() {
  final nowLocal = DateTime(2026, 11, 28, 15);
  late _MockBloc bloc;

  final done = tripOf(
    id: 'done',
    completedAtLocal: DateTime(2026, 11, 28, 10),
    stars: 5,
  );
  final older = tripOf(
    id: 'older',
    completedAtLocal: DateTime(2026, 11, 20, 18),
  );
  final cancelled = tripOf(
    id: 'cancelled',
    status: RideStatus.cancelledByRider,
  );

  setUpAll(() => registerFallbackValue(const DriverTripsRetryRequested()));

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.state).thenReturn(const DriverTripsState());
  });

  DriverTripsState loaded(
    List<Ride> trips, {
    TripFilter filter = TripFilter.all,
    DriverTripsStatus status = DriverTripsStatus.success,
  }) => DriverTripsState(
    status: status,
    filter: filter,
    all: trips,
    nowLocal: nowLocal,
  );

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    BlocProvider<DriverTripsBloc>.value(
      value: bloc,
      child: const DriverTripsView(),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('loading shows the skeleton and the filters', (tester) async {
    when(
      () => bloc.state,
    ).thenReturn(const DriverTripsState(status: DriverTripsStatus.loading));
    await pump(tester);

    expect(find.byType(DriverTripsSkeleton), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('success shows days, rows and the row details', (tester) async {
    when(() => bloc.state).thenReturn(loaded([done, older, cancelled]));
    await pump(tester);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Fri, 20 Nov'), findsOneWidget);
    expect(find.text('1 trip · Rs 520'), findsNWidgets(2));
    expect(find.textContaining('★ 5'), findsOneWidget);
    expect(find.text('Cash'), findsNWidgets(2));
    expect(find.text('Rider cancelled'), findsOneWidget);
  });

  testWidgets('a cancelled trip shows no fare and no payment', (tester) async {
    when(() => bloc.state).thenReturn(
      loaded([cancelled], filter: TripFilter.cancelled),
    );
    await pump(tester);

    expect(find.text('Rider cancelled'), findsOneWidget);
    expect(find.text('Rs 0'), findsWidgets);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('a card trip shows Card', (tester) async {
    final byCard = Ride(
      id: 'card',
      riderId: done.riderId,
      status: RideStatus.completed,
      driverId: done.driverId,
      pickup: done.pickup,
      dropoff: done.dropoff,
      rideType: done.rideType,
      route: done.route,
      fare: done.fare,
      paymentMethod: const CardPayment(brand: 'Visa', last4: '4242'),
      requestedAt: done.requestedAt,
      completedAt: done.completedAt,
    );
    when(() => bloc.state).thenReturn(loaded([byCard]));
    await pump(tester);

    expect(find.text('Card'), findsOneWidget);
  });

  testWidgets('tapping a filter chip selects that filter', (tester) async {
    when(() => bloc.state).thenReturn(loaded([done, cancelled]));
    await pump(tester);

    await tester.tap(find.text('Cancelled'));

    verify(
      () => bloc.add(const DriverTripsFilterSelected(TripFilter.cancelled)),
    ).called(1);
  });

  testWidgets('empty shows the message and keeps the filters', (tester) async {
    when(() => bloc.state).thenReturn(
      loaded(
        [done],
        filter: TripFilter.cancelled,
        status: DriverTripsStatus.empty,
      ),
    );
    await pump(tester);

    expect(find.text('No trips here'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('failure shows the error and retry asks again', (tester) async {
    when(() => bloc.state).thenReturn(
      const DriverTripsState(
        status: DriverTripsStatus.failure,
        failure: ServerFailure(),
      ),
    );
    await pump(tester);

    expect(find.text("We couldn't load your trips."), findsOneWidget);
    await tester.tap(find.text('Try again'));

    verify(() => bloc.add(const DriverTripsRetryRequested())).called(1);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360 dp, 1.3 text, dark=$dark', (tester) async {
      when(() => bloc.state).thenReturn(loaded([done, older, cancelled]));
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
    });
  }
}
