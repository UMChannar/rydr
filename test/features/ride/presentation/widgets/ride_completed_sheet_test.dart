import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_completed_sheet.dart';

import '../../../../helpers/pump_localized.dart';
import '../../ride_fixtures.dart';

void main() {
  Ride completed(PaymentMethod payment) => Ride(
    id: sampleRideId,
    riderId: sampleRiderId,
    status: RideStatus.completed,
    pickup: sampleRide.pickup,
    dropoff: sampleRide.dropoff,
    rideType: sampleRide.rideType,
    route: sampleRide.route,
    fare: sampleRide.fare,
    paymentMethod: payment,
    requestedAt: sampleRide.requestedAt,
  );

  Future<GoRouter> pump(
    WidgetTester tester,
    PaymentMethod payment, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) async {
    final router = GoRouter(
      initialLocation: '/rider/ride',
      routes: [
        GoRoute(
          path: '/rider',
          builder: (_, _) => const Scaffold(body: Text('rider home')),
          routes: [
            GoRoute(
              path: 'ride',
              builder: (_, _) => Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: RideCompletedSheet(
                    ride: completed(payment),
                    maxHeight: size.height * 0.6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpLocalizedRouter(
      router,
      dark: dark,
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('cash: shows the fare and who to pay', (tester) async {
    await pump(tester, const CashPayment());

    expect(find.text("You've arrived"), findsOneWidget);
    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('Rs 520'), findsOneWidget);
    expect(find.text('Pay Rs 520 in cash to your driver'), findsOneWidget);
    expect(find.textContaining('charged to your card'), findsNothing);
  });

  testWidgets('card: says the fare was charged to the card', (tester) async {
    await pump(tester, const CardPayment(brand: 'Visa', last4: '4242'));

    expect(find.text('Rs 520 charged to your card'), findsOneWidget);
    expect(find.textContaining('in cash'), findsNothing);
    expect(find.text('Visa •••• 4242'), findsOneWidget);
  });

  testWidgets('Done goes home and is a 48dp target', (tester) async {
    await pump(tester, const CashPayment());

    final done = find.widgetWithText(FilledButton, 'Done');
    expect(done, findsOneWidget);
    expect(tester.getSize(done).height, greaterThanOrEqualTo(48));
    await tester.tap(done);
    await tester.pumpAndSettle();

    expect(find.text('rider home'), findsOneWidget);
    expect(find.text("You've arrived"), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp and 1.3 text, dark=$dark', (
      tester,
    ) async {
      await pump(
        tester,
        const CardPayment(brand: 'Mastercard', last4: '4242'),
        dark: dark,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('scrolls instead of overflowing on a short screen', (
    tester,
  ) async {
    await pump(
      tester,
      const CashPayment(),
      textScale: 1.3,
      size: const Size(360, 400),
    );

    expect(tester.takeException(), isNull);
  });
}
