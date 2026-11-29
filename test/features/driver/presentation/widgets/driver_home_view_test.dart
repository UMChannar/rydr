import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_home_view.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_sheet.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';
import '../../../ride/ride_fixtures.dart';

class _MockDriverBloc
    extends MockBloc<DriverAvailabilityEvent, DriverAvailabilityState>
    implements DriverAvailabilityBloc {}

class _MockIncomingBloc
    extends MockBloc<IncomingRequestEvent, IncomingRequestState>
    implements IncomingRequestBloc {}

class _MockEarningsBloc extends MockBloc<EarningsEvent, EarningsState>
    implements EarningsBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  const position = Coordinates(33.7, 73.05);
  late _MockDriverBloc driver;
  late _MockIncomingBloc incoming;
  late _MockEarningsBloc earnings;
  late _MockProfileBloc profile;
  late _MockAuthBloc auth;

  setUpAll(() {
    registerFallbackValue(const DriverOfflineRequested());
    registerFallbackValue(const IncomingRequestsStopped());
    registerFallbackValue(const EarningsRefreshRequested());
  });

  void stubProfile(UserProfile value) => when(() => profile.state).thenReturn(
    UserProfileState(
      status: UserProfileStatus.success,
      uid: value.uid,
      profile: value,
    ),
  );

  setUp(() {
    driver = _MockDriverBloc();
    incoming = _MockIncomingBloc();
    earnings = _MockEarningsBloc();
    profile = _MockProfileBloc();
    auth = _MockAuthBloc();
    when(() => driver.state).thenReturn(const DriverAvailabilityState());
    when(() => incoming.state).thenReturn(const IncomingRequestState());
    when(() => auth.state).thenReturn(const AuthState());
    when(() => earnings.state).thenReturn(const EarningsState());
    when(() => earnings.isClosed).thenReturn(false);
    stubProfile(completeDriverProfile);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) async {
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<DriverAvailabilityBloc>.value(value: driver),
          BlocProvider<IncomingRequestBloc>.value(value: incoming),
          BlocProvider<EarningsBloc>.value(value: earnings),
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
        ],
        child: DriverHomeView(tileProvider: FakeTileProvider()),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    // The online halo pulses forever, so a fixed pump instead of settle.
    await tester.pump(const Duration(milliseconds: 400));
  }

  const online = DriverAvailabilityState(
    status: DriverAvailabilityStatus.online,
    driverId: 'uid-1',
    rideType: RideType.economy,
    position: position,
  );

  FilledButton filledButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('offline shows the offline status and Go online', (tester) async {
    await pump(tester);

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Go online to start receiving trips'), findsOneWidget);
    expect(find.text('Go online'), findsOneWidget);
    expect(find.text('Go offline'), findsNothing);
    expect(filledButton(tester).onPressed, isNotNull);
  });

  testWidgets('shows the vehicle and dashes for the stats', (tester) async {
    await pump(tester);

    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('White Toyota Corolla · LEB 4821'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4));
    expect(
      find.bySemanticsLabel('Trips, Not available yet'),
      findsOneWidget,
    );
  });

  group('stats from earnings', () {
    const loaded = EarningsState(
      status: EarningsStatus.success,
      today: EarningsSummary(
        earnings: 125000,
        trips: 3,
        online: Duration(hours: 4, minutes: 12, seconds: 40),
        averageFare: 40000,
      ),
      rating: 4.84,
    );

    testWidgets('show the day numbers in the tiles and the pill', (
      tester,
    ) async {
      when(() => earnings.state).thenReturn(loaded);
      await pump(tester);

      expect(find.text('Rs 1,250'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4h 12m'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('—'), findsNothing);
      expect(find.bySemanticsLabel('Trips, 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Online, 4h 12m'), findsOneWidget);
      expect(find.bySemanticsLabel('Rating, 4.8'), findsOneWidget);
      expect(find.bySemanticsLabel('TODAY, Rs 1,250'), findsOneWidget);
    });

    testWidgets('an empty week shows zeros and a dash for the rating', (
      tester,
    ) async {
      when(
        () => earnings.state,
      ).thenReturn(const EarningsState(status: EarningsStatus.empty));
      await pump(tester);

      expect(find.text('Rs 0'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('0m'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.bySemanticsLabel('Rating, Not available yet'), findsOne);
    });

    for (final status in [EarningsStatus.loading, EarningsStatus.failure]) {
      testWidgets('are dashes while ${status.name}', (tester) async {
        when(() => earnings.state).thenReturn(
          EarningsState(
            status: status,
            failure: status == EarningsStatus.failure
                ? const ServerFailure()
                : null,
          ),
        );
        await pump(tester);

        expect(find.text('—'), findsNWidgets(4));
        expect(find.bySemanticsLabel('TODAY, Not available yet'), findsOne);
      });
    }

    testWidgets('fit at 360 wide with large text', (tester) async {
      when(() => earnings.state).thenReturn(loaded);
      await pump(tester, textScale: 1.3, dark: true);

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('tapping Go online asks to go online as this driver', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Go online'));

    verify(
      () => driver.add(const DriverOnlineRequested('uid-1', RideType.economy)),
    ).called(1);
  });

  testWidgets('online shows the online status and Go offline', (tester) async {
    when(() => driver.state).thenReturn(online);
    await pump(tester);

    expect(find.text("You're online"), findsOneWidget);
    expect(find.text('Looking for trips nearby'), findsOneWidget);
    expect(find.text('Go offline'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);

    await tester.tap(find.text('Go offline'));
    verify(() => driver.add(const DriverOfflineRequested())).called(1);
  });

  testWidgets('going online disables the toggle', (tester) async {
    when(() => driver.state).thenReturn(
      const DriverAvailabilityState(
        status: DriverAvailabilityStatus.goingOnline,
        driverId: 'uid-1',
        rideType: RideType.economy,
      ),
    );
    await pump(tester);

    expect(find.text('Going online…'), findsOneWidget);
    expect(find.text('Go online'), findsOneWidget);
    expect(filledButton(tester).onPressed, isNull);
  });

  testWidgets('the toggle is disabled without driver details', (tester) async {
    stubProfile(testProfileDriver);
    await pump(tester);

    expect(filledButton(tester).onPressed, isNull);
    expect(find.text('Economy'), findsNothing);
  });

  testWidgets('a location problem shows a message with a Settings action', (
    tester,
  ) async {
    whenListen(
      driver,
      Stream.value(
        const DriverAvailabilityState(
          locationProblem: DriverLocationProblem.servicesOff,
        ),
      ),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(find.text('Turn on your device location to go online.'), findsOne);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    verify(
      () => driver.add(
        const DriverLocationSettingsRequested(LocationSettingsTarget.device),
      ),
    ).called(1);
  });

  testWidgets('blocked permission points to the app settings', (tester) async {
    whenListen(
      driver,
      Stream.value(
        const DriverAvailabilityState(
          locationProblem: DriverLocationProblem.permissionBlocked,
        ),
      ),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(
      find.text('Allow location to go online and receive trips.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    verify(
      () => driver.add(
        const DriverLocationSettingsRequested(LocationSettingsTarget.app),
      ),
    ).called(1);
  });

  testWidgets('a failure shows its message', (tester) async {
    whenListen(
      driver,
      Stream.value(const DriverAvailabilityState(failure: ServerFailure())),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(find.text(const ServerFailure().message), findsOneWidget);
  });

  testWidgets('the menu button opens the drawer', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out'), findsOneWidget);
  });

  group('incoming requests', () {
    final withRequest = IncomingRequestState(
      status: IncomingRequestStatus.watching,
      driverId: 'uid-1',
      query: const OpenRideRequestsQuery(
        center: position,
        rideType: RideType.economy,
      ),
      open: [sampleRide],
      current: sampleRide,
      secondsLeft: 15,
    );

    testWidgets('the sheet replaces the status sheet while a request is on '
        'screen', (tester) async {
      when(() => driver.state).thenReturn(online);
      when(() => incoming.state).thenReturn(withRequest);
      await pump(tester);

      expect(find.byType(IncomingRequestSheet), findsOneWidget);
      expect(find.text('Accept ride'), findsOneWidget);
      expect(find.text('Go offline'), findsNothing);
    });

    testWidgets('a new request is announced once, not on every tick', (
      tester,
    ) async {
      final states = StreamController<IncomingRequestState>();
      addTearDown(states.close);
      whenListen(
        incoming,
        states.stream,
        initialState: const IncomingRequestState(),
      );
      await pump(tester);
      tester.takeAnnouncements();

      states
        ..add(withRequest)
        ..add(withRequest.copyWith(secondsLeft: 14))
        ..add(withRequest.copyWith(secondsLeft: 13));
      await tester.pump(const Duration(milliseconds: 400));

      final announcements = tester.takeAnnouncements();
      expect(announcements, hasLength(1));
      expect(announcements.single.message, 'New Economy request, Rs 520');
    });

    testWidgets('the status sheet shows when no request is on screen', (
      tester,
    ) async {
      when(() => driver.state).thenReturn(online);
      await pump(tester);

      expect(find.text('Accept ride'), findsNothing);
      expect(find.text('Go offline'), findsOneWidget);
    });

    testWidgets('going online starts watching requests around the driver', (
      tester,
    ) async {
      whenListen(
        driver,
        Stream.value(online),
        initialState: const DriverAvailabilityState(
          status: DriverAvailabilityStatus.goingOnline,
          driverId: 'uid-1',
          rideType: RideType.economy,
        ),
      );
      await pump(tester);

      verify(
        () => incoming.add(
          const IncomingRequestsWatched(
            OpenRideRequestsQuery(
              center: position,
              rideType: RideType.economy,
            ),
            'uid-1',
          ),
        ),
      ).called(1);
    });

    testWidgets('going offline stops watching', (tester) async {
      whenListen(
        driver,
        Stream.value(const DriverAvailabilityState()),
        initialState: online,
      );
      await pump(tester);

      verify(() => incoming.add(const IncomingRequestsStopped())).called(1);
    });

    testWidgets('the status header says Trip accepted after an accept', (
      tester,
    ) async {
      when(() => driver.state).thenReturn(online);
      when(
        () => incoming.state,
      ).thenReturn(const IncomingRequestState(acceptedRideId: 'a'));
      await pump(tester);

      expect(find.text('Trip accepted'), findsOneWidget);
    });

    group('accepting a request', () {
      late GoRouter router;
      late ValueNotifier<bool> homeShown;
      var leaveHomeFirst = false;

      setUp(() {
        leaveHomeFirst = false;
        homeShown = ValueNotifier<bool>(true);
        addTearDown(homeShown.dispose);
        when(() => incoming.isClosed).thenReturn(false);
      });

      Future<void> pumpRouted(
        WidgetTester tester, {
        bool dark = false,
        double textScale = 1,
      }) async {
        router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => ValueListenableBuilder<bool>(
                valueListenable: homeShown,
                builder: (context, shown, _) => shown
                    ? DriverHomeView(tileProvider: FakeTileProvider())
                    : const SizedBox.shrink(),
              ),
            ),
            GoRoute(
              path: '/driver/trip/:rideId',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      if (!leaveHomeFirst) {
                        context.pop();
                        return;
                      }
                      // The home goes first (on the next frame), then the trip.
                      homeShown.value = false;
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => context.pop(),
                      );
                    },
                    child: Text('trip ${state.pathParameters['rideId']}'),
                  ),
                ),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpLocalizedRouter(
          router,
          wrap: (child) => MultiBlocProvider(
            providers: [
              BlocProvider<DriverAvailabilityBloc>.value(value: driver),
              BlocProvider<IncomingRequestBloc>.value(value: incoming),
              BlocProvider<EarningsBloc>.value(value: earnings),
              BlocProvider<UserProfileBloc>.value(value: profile),
              BlocProvider<AuthBloc>.value(value: auth),
            ],
            child: child,
          ),
          dark: dark,
          textScale: textScale,
        );
        await tester.pump(const Duration(milliseconds: 400));
      }

      testWidgets('opens the trip for the accepted ride', (tester) async {
        when(() => driver.state).thenReturn(online);
        whenListen(
          incoming,
          Stream.value(const IncomingRequestState(acceptedRideId: 'ride-9')),
          initialState: const IncomingRequestState(),
        );

        await pumpRouted(tester);
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('trip ride-9'), findsOneWidget);
        verifyNever(() => incoming.add(const IncomingRequestTripEnded()));
        expect(find.text('Trip accepted. Head to the pickup.'), findsNothing);
      });

      testWidgets('leaving the trip lets the next request in', (tester) async {
        when(() => driver.state).thenReturn(online);
        whenListen(
          incoming,
          Stream.value(const IncomingRequestState(acceptedRideId: 'ride-9')),
          initialState: const IncomingRequestState(),
        );
        await pumpRouted(tester);
        await tester.pump(const Duration(milliseconds: 400));

        await tester.tap(find.text('trip ride-9'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        verify(() => incoming.add(const IncomingRequestTripEnded())).called(1);
        verify(() => earnings.add(const EarningsRefreshRequested())).called(1);
        expect(find.text('trip ride-9'), findsNothing);
      });

      testWidgets('nothing is added if the home is gone when the trip ends', (
        tester,
      ) async {
        leaveHomeFirst = true;
        when(() => driver.state).thenReturn(online);
        whenListen(
          incoming,
          Stream.value(const IncomingRequestState(acceptedRideId: 'ride-9')),
          initialState: const IncomingRequestState(),
        );
        await pumpRouted(tester);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('trip ride-9'), findsOneWidget);

        await tester.tap(find.text('trip ride-9'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('trip ride-9'), findsNothing);
        verifyNever(() => incoming.add(const IncomingRequestTripEnded()));
        verifyNever(() => earnings.add(any()));
      });
    });

    for (final notice in IncomingRequestNotice.values) {
      testWidgets('the ${notice.name} notice shows a snackbar', (tester) async {
        whenListen(
          incoming,
          Stream.value(
            IncomingRequestState(notice: notice, noticeId: 1),
          ),
          initialState: const IncomingRequestState(),
        );
        await pump(tester);

        expect(
          find.text(
            notice == IncomingRequestNotice.unavailable
                ? 'That request is no longer available.'
                : 'Request declined because time ran out.',
          ),
          findsOneWidget,
        );
      });
    }

    group('earnings and trip history links', () {
      late GoRouter router;

      Future<void> pumpRouted(WidgetTester tester) async {
        router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) =>
                  DriverHomeView(tileProvider: FakeTileProvider()),
            ),
            GoRoute(
              path: '/driver/earnings',
              builder: (context, state) => const Text('earnings page'),
            ),
            GoRoute(
              path: '/driver/trips',
              builder: (context, state) => const Text('trips page'),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpLocalizedRouter(
          router,
          wrap: (child) => MultiBlocProvider(
            providers: [
              BlocProvider<DriverAvailabilityBloc>.value(value: driver),
              BlocProvider<IncomingRequestBloc>.value(value: incoming),
              BlocProvider<EarningsBloc>.value(value: earnings),
              BlocProvider<UserProfileBloc>.value(value: profile),
              BlocProvider<AuthBloc>.value(value: auth),
            ],
            child: child,
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }

      Future<void> openMenu(WidgetTester tester) async {
        await tester.tap(find.byTooltip('Menu'));
        await tester.pumpAndSettle();
      }

      testWidgets('the menu lists Earnings and Trip history', (tester) async {
        await pumpRouted(tester);
        await openMenu(tester);

        expect(find.text('Earnings'), findsOneWidget);
        expect(find.text('Trip history'), findsOneWidget);
      });

      testWidgets('the Earnings entry closes the menu and opens earnings', (
        tester,
      ) async {
        await pumpRouted(tester);
        await openMenu(tester);

        await tester.tap(find.text('Earnings'));
        await tester.pumpAndSettle();

        expect(find.text('earnings page'), findsOneWidget);
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Sign out'), findsNothing);
      });

      testWidgets('the Trip history entry opens the trip history', (
        tester,
      ) async {
        await pumpRouted(tester);
        await openMenu(tester);

        await tester.tap(find.text('Trip history'));
        await tester.pumpAndSettle();

        expect(find.text('trips page'), findsOneWidget);
      });

      testWidgets('the TODAY pill opens earnings', (tester) async {
        await pumpRouted(tester);

        await tester.tap(find.text('TODAY'));
        await tester.pumpAndSettle();

        expect(find.text('earnings page'), findsOneWidget);
      });
    });

    for (final dark in [false, true]) {
      testWidgets('a request has no overflow at 360x640, 1.3 text, '
          'dark=$dark', (tester) async {
        when(() => driver.state).thenReturn(online);
        when(() => incoming.state).thenReturn(withRequest);
        await pump(
          tester,
          dark: dark,
          textScale: 1.3,
          size: const Size(360, 640),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Accept ride'), findsOneWidget);
      });
    }

    for (final (name, state, failure) in const [
      (
        'an accept failure',
        IncomingRequestState(actionFailure: NetworkFailure()),
        NetworkFailure(),
      ),
      (
        'a feed failure',
        IncomingRequestState(failure: ServerFailure()),
        ServerFailure(),
      ),
    ]) {
      testWidgets('$name shows its message', (tester) async {
        whenListen(
          incoming,
          Stream.value(state),
          initialState: const IncomingRequestState(),
        );
        await pump(tester);

        expect(find.text(failure.message), findsOneWidget);
      });
    }
  });

  for (final dark in [false, true]) {
    for (final isOnline in [false, true]) {
      for (final size in const [Size(360, 640), Size(360, 740)]) {
        testWidgets(
          'no overflow at ${size.width.toInt()}x${size.height.toInt()}, '
          '1.3 text, dark=$dark, online=$isOnline',
          (tester) async {
            if (isOnline) when(() => driver.state).thenReturn(online);
            await pump(tester, dark: dark, textScale: 1.3, size: size);

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
