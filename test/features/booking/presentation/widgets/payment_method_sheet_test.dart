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
import 'package:rydr/features/booking/presentation/widgets/payment_method_sheet.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_tile.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_methods_skeleton.dart';

import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

const _visa = CardPayment(brand: 'Visa', last4: '4242');
const _loaded = CheckoutState(
  paymentMethods: [CashPayment(), _visa],
  methodsStatus: PaymentMethodsStatus.success,
);

void main() {
  late MockCheckoutBloc checkout;

  setUpAll(() {
    registerFallbackValue(const CheckoutStarted());
    registerFallbackValue(const PaymentMethodSelected(_visa));
  });
  setUp(() => checkout = MockCheckoutBloc());

  /// Opens the sheet from a button, like the trip sheet's row does.
  Future<void> open(
    WidgetTester tester,
    CheckoutState state, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 640),
  }) async {
    whenListen(
      checkout,
      const Stream<CheckoutState>.empty(),
      initialState: state,
    );
    await tester.pumpLocalized(
      BlocProvider<CheckoutBloc>.value(
        value: checkout,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => BlocProvider<CheckoutBloc>.value(
                  value: checkout,
                  child: const PaymentMethodSheet(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows a skeleton while loading', (tester) async {
    await open(
      tester,
      const CheckoutState(methodsStatus: PaymentMethodsStatus.loading),
    );
    expect(find.byType(PaymentMethodsSkeleton), findsOneWidget);
  });

  testWidgets('lists the methods with the selected one checked', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester, _loaded);
    expect(find.byType(PaymentMethodTile), findsNWidgets(2));
    expect(
      tester.getSemantics(find.byType(PaymentMethodTile).first),
      matchesSemantics(
        label: 'Cash, Pay the driver at drop-off',
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a failed load shows the message and retries', (tester) async {
    await open(
      tester,
      const CheckoutState(
        methodsStatus: PaymentMethodsStatus.failure,
        methodsFailure: NetworkFailure(),
      ),
    );
    expect(find.text(const NetworkFailure().message), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => checkout.add(const CheckoutStarted())).called(1);
  });

  testWidgets('tapping a card selects it and keeps the sheet open', (
    tester,
  ) async {
    await open(tester, _loaded);
    await tester.tap(find.text('Visa •••• 4242'));
    await tester.pumpAndSettle();
    verify(() => checkout.add(const PaymentMethodSelected(_visa))).called(1);
    expect(find.byType(PaymentMethodSheet), findsOneWidget);
  });

  testWidgets('Done closes the sheet', (tester) async {
    await open(tester, _loaded);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentMethodSheet), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('does not overflow at 360x640, text 1.3, dark=$dark', (
      tester,
    ) async {
      await open(tester, _loaded, dark: dark, textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(find.text('Done'), findsOneWidget);
    });
  }
}
