import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_setup_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../auth/auth_fixtures.dart';
import '../../profile_fixtures.dart';

class _MockFormBloc extends MockBloc<ProfileFormEvent, ProfileFormState>
    implements ProfileFormBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  late _MockFormBloc bloc;
  late _MockAuthBloc authBloc;

  const rider = ProfileFormState(
    status: ProfileFormStatus.ready,
    uid: 'uid-1',
    draft: ProfileDraft(role: UserRole.rider),
  );
  const driverStep1 = ProfileFormState(
    status: ProfileFormStatus.ready,
    uid: 'uid-1',
    draft: ProfileDraft(role: UserRole.driver),
  );
  final driverStep2 = driverStep1.copyWith(
    step: ProfileFormStep.vehicle,
    draft: validDriverDraft,
  );

  setUpAll(() => registerFallbackValue(const ProfileFormSubmitted()));

  setUp(() {
    bloc = _MockFormBloc();
    authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenReturn(
      const AuthState(status: AuthStatus.authenticated, user: testUser),
    );
  });

  Future<void> pump(
    WidgetTester tester,
    ProfileFormState state, {
    bool dark = false,
    double textScale = 1,
  }) {
    whenListen(
      bloc,
      const Stream<ProfileFormState>.empty(),
      initialState: state,
    );
    return tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<ProfileFormBloc>.value(value: bloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: const ProfileSetupView(),
      ),
      dark: dark,
      textScale: textScale,
    );
  }

  testWidgets('shows nothing before the form started', (tester) async {
    await pump(tester, const ProfileFormState());

    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('rider form shows its fields and the verified phone', (
    tester,
  ) async {
    await pump(tester, rider);

    expect(find.text('Tell us about you'), findsOneWidget);
    expect(find.text('FULL NAME'), findsOneWidget);
    expect(find.textContaining('EMAIL'), findsOneWidget);
    expect(find.textContaining('(optional, for receipts)'), findsOneWidget);
    expect(find.text(testUser.phoneNumber), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.text('Finish setup'), findsOneWidget);
    expect(find.byTooltip('Add profile photo'), findsOneWidget);
  });

  testWidgets('typing in the rider name dispatches ProfileFieldChanged', (
    tester,
  ) async {
    await pump(tester, rider);

    await tester.enterText(find.byType(TextField).first, 'Sara');

    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ProfileFieldChanged;
    expect(event.field, ProfileField.name);
    expect(event.value, 'Sara');
  });

  testWidgets('finish setup dispatches ProfileFormSubmitted', (tester) async {
    await pump(tester, rider);

    await tester.ensureVisible(find.text('Finish setup'));
    await tester.tap(find.text('Finish setup'));

    verify(() => bloc.add(any(that: isA<ProfileFormSubmitted>()))).called(1);
  });

  testWidgets('shows inline errors from the state', (tester) async {
    await pump(
      tester,
      rider.copyWith(
        showErrors: true,
        errors: const {
          ProfileField.name: ProfileFieldError.required,
          ProfileField.email: ProfileFieldError.invalid,
        },
      ),
    );

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(
      find.text('Enter a valid email, like you@example.com.'),
      findsOneWidget,
    );
  });

  testWidgets('the button shows a spinner while saving', (tester) async {
    await pump(
      tester,
      rider.copyWith(status: ProfileFormStatus.submitting),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Finish setup'), findsNothing);
  });

  testWidgets('driver step one has the personal fields and no back button', (
    tester,
  ) async {
    await pump(tester, driverStep1);

    expect(find.text('DRIVER SETUP · STEP 1 OF 2'), findsOneWidget);
    expect(find.text('About you'), findsOneWidget);
    expect(find.text('CNIC NUMBER'), findsOneWidget);
    expect(find.text('DRIVING LICENCE NO.'), findsOneWidget);
    expect(
      find.text(
        'Demo build: details are stored as text only and are never verified.',
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.text('Next: your vehicle'), findsOneWidget);
  });

  testWidgets('next dispatches ProfilePersonalStepSubmitted', (tester) async {
    await pump(tester, driverStep1);

    await tester.tap(find.text('Next: your vehicle'));

    verify(
      () => bloc.add(any(that: isA<ProfilePersonalStepSubmitted>())),
    ).called(1);
  });

  testWidgets('typing a CNIC formats it before dispatching', (tester) async {
    await pump(tester, driverStep1);

    await tester.enterText(find.byType(TextField).at(1), '6110148291735');

    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ProfileFieldChanged;
    expect(event.field, ProfileField.cnic);
    expect(event.value, '61101-4829173-5');
  });

  testWidgets('driver step two has the vehicle fields and a back button', (
    tester,
  ) async {
    await pump(tester, driverStep2);

    expect(find.text('DRIVER SETUP · STEP 2 OF 2'), findsOneWidget);
    expect(find.text('Your vehicle'), findsOneWidget);
    expect(find.text('Bike'), findsOneWidget);
    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('Comfort'), findsOneWidget);
    expect(find.text('COLOUR · White'), findsOneWidget);
    expect(find.text('NUMBER PLATE'), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('Finish setup'), findsOneWidget);
  });

  testWidgets('ride type, colour and back dispatch events', (tester) async {
    await pump(tester, driverStep2);

    await tester.tap(find.text('Comfort'));
    await tester.tap(find.bySemanticsLabel('Blue'));
    await tester.tap(find.byTooltip('Back'));

    final events = verify(() => bloc.add(captureAny())).captured;
    expect(
      events.whereType<ProfileRideTypeSelected>().single.rideType,
      RideType.comfort,
    );
    expect(
      events.whereType<ProfileVehicleColorSelected>().single.color,
      VehicleColor.blue,
    );
    expect(events.whereType<ProfileStepBackRequested>(), hasLength(1));
  });

  testWidgets('a ride type option is found and tapped by its semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, driverStep2);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Comfort')),
      matchesSemantics(
        label: 'Comfort',
        hint: '2018+',
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: false,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.tap(find.semantics.byLabel('Comfort'));

    expect(
      verify(() => bloc.add(captureAny())).captured.single,
      isA<ProfileRideTypeSelected>().having(
        (e) => e.rideType,
        'rideType',
        RideType.comfort,
      ),
    );
    handle.dispose();
  });

  testWidgets('rider fields are read-only while submitting', (tester) async {
    await pump(tester, rider.copyWith(status: ProfileFormStatus.submitting));

    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields, hasLength(2));
    expect(fields.every((field) => field.readOnly), isTrue);
  });

  testWidgets('driver step two ignores taps while submitting', (tester) async {
    await pump(
      tester,
      driverStep2.copyWith(status: ProfileFormStatus.submitting),
    );

    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields.every((field) => field.readOnly), isTrue);
    await tester.tap(find.text('Comfort'));
    await tester.tap(find.bySemanticsLabel('Blue'));
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('the avatar picker is inert while submitting', (tester) async {
    await pump(tester, rider.copyWith(status: ProfileFormStatus.submitting));

    await tester.tap(find.byTooltip('Add profile photo'));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Take photo'), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('step back is locked while submitting', (tester) async {
    await pump(
      tester,
      driverStep2.copyWith(status: ProfileFormStatus.submitting),
    );

    expect(find.byTooltip('Back'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pump();
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('system back on step two goes back when not saving', (
    tester,
  ) async {
    await pump(tester, driverStep2);

    await tester.binding.handlePopRoute();
    await tester.pump();

    verify(() => bloc.add(any(that: isA<ProfileStepBackRequested>())))
        .called(1);
  });

  testWidgets('a save failure is shown in a snackbar', (tester) async {
    whenListen(
      bloc,
      Stream.value(
        rider.copyWith(
          status: ProfileFormStatus.failure,
          failure: const ServerFailure(),
        ),
      ),
      initialState: rider,
    );
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<ProfileFormBloc>.value(value: bloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: const ProfileSetupView(),
      ),
    );
    await tester.pump();

    expect(find.text(const ServerFailure().message), findsOneWidget);
  });

  testWidgets('a photo failure is shown in a snackbar', (tester) async {
    whenListen(
      bloc,
      Stream.value(rider.copyWith(photoFailure: const UnexpectedFailure())),
      initialState: rider,
    );
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<ProfileFormBloc>.value(value: bloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: const ProfileSetupView(),
      ),
    );
    await tester.pump();

    expect(
      find.text("We couldn't get that photo. Please try again."),
      findsOneWidget,
    );
  });

  testWidgets('tapping the avatar offers camera and library', (tester) async {
    await pump(tester, rider);

    await tester.tap(find.byTooltip('Add profile photo'));
    await tester.pumpAndSettle();

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);

    await tester.tap(find.text('Choose from library'));
    await tester.pumpAndSettle();

    final event =
        verify(() => bloc.add(captureAny())).captured.single
            as ProfilePhotoRequested;
    expect(event.source.name, 'gallery');
  });

  group('layout', () {
    final states = {
      'rider': rider.copyWith(
        showErrors: true,
        errors: const {
          ProfileField.name: ProfileFieldError.invalid,
          ProfileField.email: ProfileFieldError.invalid,
        },
      ),
      'driver step 1': driverStep1.copyWith(
        showErrors: true,
        errors: const {
          ProfileField.name: ProfileFieldError.invalid,
          ProfileField.cnic: ProfileFieldError.invalid,
          ProfileField.licence: ProfileFieldError.invalid,
        },
      ),
      'driver step 2': driverStep2.copyWith(
        showErrors: true,
        errors: const {
          ProfileField.vehicleMake: ProfileFieldError.tooLong,
          ProfileField.vehicleModel: ProfileFieldError.tooLong,
          ProfileField.plate: ProfileFieldError.invalid,
        },
      ),
    };
    for (final entry in states.entries) {
      for (final dark in [false, true]) {
        testWidgets(
          '${entry.key} fits 360dp at text scale 1.3 (${dark ? 'dark' : 'light'})',
          (tester) async {
            await pump(tester, entry.value, dark: dark, textScale: 1.3);

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
