import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_event.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_state.dart';
import 'package:rydr/features/auth/presentation/widgets/phone_entry_view.dart';

import '../../../../helpers/pump_localized.dart';

class _MockPhoneEntryBloc extends MockBloc<PhoneEntryEvent, PhoneEntryState>
    implements PhoneEntryBloc {}

void main() {
  late _MockPhoneEntryBloc bloc;

  setUpAll(() => registerFallbackValue(const PhoneSubmitted()));
  setUp(() => bloc = _MockPhoneEntryBloc());

  Future<void> pump(WidgetTester tester, PhoneEntryState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpLocalized(
      BlocProvider<PhoneEntryBloc>.value(
        value: bloc,
        child: const PhoneEntryView(),
      ),
    );
  }

  testWidgets('renders the copy, country code and disabled send button', (
    tester,
  ) async {
    await pump(tester, const PhoneEntryState());

    expect(find.text("What's your phone number?"), findsOneWidget);
    expect(find.text('+92'), findsOneWidget);
    expect(find.text('Standard SMS rates may apply.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send code'))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('typing dispatches PhoneNumberChanged', (tester) async {
    await pump(tester, const PhoneEntryState());

    await tester.enterText(find.byType(TextField), '300');

    verify(
      () => bloc.add(any(that: isA<PhoneNumberChanged>())),
    ).called(1);
  });

  testWidgets('send button dispatches PhoneSubmitted when enabled', (
    tester,
  ) async {
    await pump(tester, const PhoneEntryState(input: '3001234567'));

    await tester.tap(find.text('Send code'));

    verify(() => bloc.add(any(that: isA<PhoneSubmitted>()))).called(1);
  });

  testWidgets('shows a spinner while loading', (tester) async {
    await pump(
      tester,
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.loading,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Send code'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    verifyNever(() => bloc.add(any()));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    await tester.tap(find.text('+92'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('shows the inline validation error', (tester) async {
    await pump(
      tester,
      const PhoneEntryState(
        input: '30',
        inputError: PhoneNumberError.tooShort,
        showErrors: true,
      ),
    );

    expect(find.text('That number is too short.'), findsOneWidget);
  });

  testWidgets('shows the server failure message', (tester) async {
    await pump(
      tester,
      const PhoneEntryState(
        input: '3001234567',
        status: PhoneEntryStatus.failure,
        failure: AuthFailure("That phone number doesn't look right."),
      ),
    );

    expect(find.text("That phone number doesn't look right."), findsOneWidget);
  });

  testWidgets('does not overflow at text scale 1.3', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pump(tester, const PhoneEntryState(input: '3001234567'));

    expect(tester.takeException(), isNull);
  });
}
