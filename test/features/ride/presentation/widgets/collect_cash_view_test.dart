import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/presentation/widgets/collect_cash_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../driver_trip_test_helpers.dart';

void main() {
  Future<GoRouter> pump(
    WidgetTester tester, {
    PaymentMethod payment = const CashPayment(),
    bool dark = false,
    double textScale = 1,
  }) async {
    final ride = tripRide(RideStatus.completed, payment: payment);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/cash'),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/cash',
          builder: (context, state) => Scaffold(
            body: CollectCashView(
              ride: ride,
              payout: const DriverPayoutCalculator().split(ride.fare.total),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpLocalizedRouter(
      router,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('cash: the fare to collect, the trip and the breakdown', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Trip completed · Faisal Mosque'), findsOneWidget);
    expect(find.text('Collect from rider'), findsOneWidget);
    expect(find.text('Rs 520'), findsNWidgets(2));
    expect(find.text('6.4 km · 25 min · Economy'), findsOneWidget);
    expect(find.text('Trip fare'), findsOneWidget);
    expect(find.text('Rydr commission (demo 15%)'), findsOneWidget);
    expect(find.text('-Rs 78'), findsOneWidget);
    expect(find.text('You earn'), findsOneWidget);
    expect(find.text('Rs 442'), findsOneWidget);
    expect(find.text('Cash received'), findsOneWidget);
    expect(find.text('Paid by card'), findsNothing);
  });

  testWidgets('the time taken runs from the start to the completion', (
    tester,
  ) async {
    await pump(tester);

    // Started at 14:13 and completed at 14:38 in the fixture, while the
    // route was estimated at 18 minutes.
    expect(find.textContaining('25 min'), findsOneWidget);
    expect(find.textContaining('18 min'), findsNothing);
  });

  testWidgets('Cash received leaves the trip', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Cash received'));
    await tester.pumpAndSettle();

    expect(find.byType(CollectCashView), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('card: nothing to collect, Done leaves the trip', (
    tester,
  ) async {
    await pump(
      tester,
      payment: const CardPayment(brand: 'Visa', last4: '4242'),
    );

    expect(find.text('Paid by card'), findsOneWidget);
    expect(find.text('Collect from rider'), findsNothing);
    expect(find.text('Cash received'), findsNothing);
    expect(find.text('You earn'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final payment in [
      const CashPayment(),
      const CardPayment(brand: 'Visa', last4: '4242'),
    ]) {
      testWidgets(
        'fits at 360 dp and text scale 1.3 (dark: $dark, ${payment.runtimeType})',
        (tester) async {
          await pump(tester, payment: payment, dark: dark, textScale: 1.3);

          expect(tester.takeException(), isNull);
          expect(find.text('You earn'), findsOneWidget);
        },
      );
    }
  }
}
