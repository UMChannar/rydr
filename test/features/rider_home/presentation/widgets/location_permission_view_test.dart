import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/widgets/location_permission_view.dart';
import 'package:rydr/features/rider_home/presentation/widgets/permission_prompt_mode.dart';

import '../../../../helpers/pump_localized.dart';

class _MockLocationBloc extends MockBloc<LocationEvent, LocationState>
    implements LocationBloc {}

void main() {
  late _MockLocationBloc bloc;

  setUp(() {
    bloc = _MockLocationBloc();
    when(() => bloc.state).thenReturn(const LocationState());
  });

  Future<void> pump(
    WidgetTester tester,
    PermissionPromptMode mode, {
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    BlocProvider<LocationBloc>.value(
      value: bloc,
      child: Scaffold(body: LocationPermissionView(mode: mode)),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('ask mode shows the reasons and dispatches the buttons', (
    tester,
  ) async {
    await pump(tester, PermissionPromptMode.ask);

    expect(find.text('Allow location access'), findsOneWidget);
    expect(find.text('Set your pickup point automatically'), findsOneWidget);
    expect(find.text('Show drivers near you'), findsOneWidget);
    expect(find.text('Track your trip live'), findsOneWidget);

    await tester.ensureVisible(find.text('Allow while using app'));
    await tester.tap(find.text('Allow while using app'));
    verify(() => bloc.add(const LocationPermissionRequested())).called(1);

    await tester.ensureVisible(find.text('Not now'));
    await tester.tap(find.text('Not now'));
    verify(() => bloc.add(const LocationPromptDismissed())).called(1);
  });

  testWidgets('ask mode shows a spinner while the system dialog is open', (
    tester,
  ) async {
    when(
      () => bloc.state,
    ).thenReturn(const LocationState(isRequesting: true));
    await pump(tester, PermissionPromptMode.ask);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Allow while using app'), findsNothing);
  });

  testWidgets('blocked mode opens the app settings', (tester) async {
    await pump(tester, PermissionPromptMode.blocked);

    expect(find.text('Location is turned off'), findsOneWidget);
    expect(find.text('Set your pickup point automatically'), findsNothing);

    await tester.tap(find.text('Open Settings'));
    verify(
      () => bloc.add(
        const LocationSettingsRequested(LocationSettingsTarget.app),
      ),
    ).called(1);

    await tester.tap(find.text('Enter pickup manually'));
    verify(() => bloc.add(const LocationPromptDismissed())).called(1);
  });

  testWidgets('services-off mode opens the device location settings', (
    tester,
  ) async {
    await pump(tester, PermissionPromptMode.servicesOff);

    expect(find.text('Location services are off'), findsOneWidget);

    await tester.tap(find.text('Open location settings'));
    verify(
      () => bloc.add(
        const LocationSettingsRequested(LocationSettingsTarget.device),
      ),
    ).called(1);
  });

  for (final mode in PermissionPromptMode.values) {
    for (final dark in [false, true]) {
      testWidgets('$mode does not overflow at 360dp, 1.3 text, dark=$dark', (
        tester,
      ) async {
        await pump(tester, mode, dark: dark, textScale: 1.3);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final (mode, labels) in [
    (PermissionPromptMode.ask, ['Allow while using app', 'Not now']),
    (PermissionPromptMode.blocked, ['Open Settings', 'Enter pickup manually']),
    (
      PermissionPromptMode.servicesOff,
      ['Open location settings', 'Enter pickup manually'],
    ),
  ]) {
    testWidgets('$mode keeps its buttons on screen at 360x740', (
      tester,
    ) async {
      await pump(tester, mode);

      for (final label in labels) {
        final rect = tester.getRect(
          find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        );
        expect(rect.bottom, lessThanOrEqualTo(740), reason: label);
        expect(rect.top, greaterThanOrEqualTo(0), reason: label);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
