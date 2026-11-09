import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_row.dart';

import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

const _visa = CardPayment(brand: 'Visa', last4: '4242');

void main() {
  late MockCheckoutBloc checkout;

  setUpAll(() => registerFallbackValue(const CheckoutStarted()));
  setUp(() => checkout = MockCheckoutBloc());

  Future<void> pump(WidgetTester tester, CheckoutState state) {
    whenListen(
      checkout,
      const Stream<CheckoutState>.empty(),
      initialState: state,
    );
    return tester.pumpLocalized(
      BlocProvider<CheckoutBloc>.value(
        value: checkout,
        child: const Scaffold(body: PaymentMethodRow()),
      ),
    );
  }

  testWidgets('shows cash', (tester) async {
    await pump(tester, const CheckoutState());
    expect(find.text('Cash'), findsOneWidget);
  });

  testWidgets('shows the selected card', (tester) async {
    await pump(tester, const CheckoutState(selectedPayment: _visa));
    expect(find.text('Visa •••• 4242'), findsOneWidget);
  });

  testWidgets('tapping opens the payment sheet', (tester) async {
    await pump(tester, const CheckoutState());
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('Payment'), findsOneWidget);
  });

  testWidgets('a failed load is retried when the sheet opens', (tester) async {
    await pump(
      tester,
      const CheckoutState(
        methodsStatus: PaymentMethodsStatus.failure,
        methodsFailure: NetworkFailure(),
      ),
    );
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    verify(() => checkout.add(const CheckoutStarted())).called(1);
  });

  testWidgets('is disabled while a ride is being requested', (tester) async {
    await pump(
      tester,
      const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
    );
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('Payment'), findsNothing);
  });
}
