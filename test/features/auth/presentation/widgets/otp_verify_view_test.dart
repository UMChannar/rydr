import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_event.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_state.dart';
import 'package:rydr/features/auth/presentation/widgets/otp_verify_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../../auth_fixtures.dart';

class _MockOtpVerifyBloc extends MockBloc<OtpVerifyEvent, OtpVerifyState>
    implements OtpVerifyBloc {}

void main() {
  late _MockOtpVerifyBloc bloc;

  setUpAll(() => registerFallbackValue(const OtpSubmitted()));
  setUp(() => bloc = _MockOtpVerifyBloc());

  Future<void> pump(WidgetTester tester, OtpVerifyState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpLocalized(
      BlocProvider<OtpVerifyBloc>.value(
        value: bloc,
        child: const OtpVerifyView(),
      ),
    );
  }

  const ready = OtpVerifyState(
    status: OtpVerifyStatus.ready,
    challenge: testChallenge,
    resendSecondsLeft: 24,
  );

  testWidgets('shows the formatted phone number and countdown', (tester) async {
    await pump(tester, ready);

    expect(
      find.text('We texted a 6-digit code to +92 300 123 4567.'),
      findsOneWidget,
    );
    expect(find.text('Resend code in 0:24'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the demo hint when a demo code is set', (tester) async {
    await pump(tester, ready);

    expect(find.text('Demo mode: use code 123456'), findsOneWidget);
  });

  testWidgets('hides the demo hint without a demo code', (tester) async {
    await pump(
      tester,
      ready.copyWith(
        challenge: const OtpChallenge(
          verificationId: 'v',
          phoneNumber: testPhone,
        ),
      ),
    );

    expect(find.textContaining('Demo mode'), findsNothing);
  });

  testWidgets('shows the failure message', (tester) async {
    await pump(
      tester,
      ready.copyWith(
        status: OtpVerifyStatus.failure,
        failure: const AuthFailure(
          "That code isn't right. Check it and try again.",
        ),
      ),
    );

    expect(
      find.text("That code isn't right. Check it and try again."),
      findsOneWidget,
    );
  });

  testWidgets('verify is disabled below 6 digits', (tester) async {
    await pump(tester, ready.copyWith(code: '123'));

    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Verify'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('verify is enabled at 6 digits', (tester) async {
    await pump(tester, ready.copyWith(code: '123456'));

    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Verify'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'while verifying the button stays enabled, spins and ignores taps',
    (
      tester,
    ) async {
      await pump(
        tester,
        ready.copyWith(status: OtpVerifyStatus.verifying, code: '123456'),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      verifyNever(() => bloc.add(any(that: isA<OtpSubmitted>())));
    },
  );

  testWidgets('shows the resend button when the countdown is over', (
    tester,
  ) async {
    await pump(tester, ready.copyWith(resendSecondsLeft: 0));

    await tester.tap(find.text('Resend code'));

    verify(() => bloc.add(any(that: isA<OtpResendRequested>()))).called(1);
  });

  testWidgets('typing a digit dispatches OtpCodeChanged', (tester) async {
    await pump(tester, ready);

    await tester.enterText(find.byType(TextField), '4');

    verify(() => bloc.add(any(that: isA<OtpCodeChanged>()))).called(1);
  });

  testWidgets('does not overflow at text scale 1.3', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pump(tester, ready.copyWith(code: '1234'));

    expect(tester.takeException(), isNull);
  });
}
