import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_state.dart';
import 'package:rydr/features/booking/presentation/widgets/pick_on_map_view.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

class _MockPick extends MockBloc<PickOnMapEvent, PickOnMapState>
    implements PickOnMapBloc {}

void main() {
  late _MockPick bloc;
  const pin = Coordinates(33.71, 73.06);

  setUpAll(() => registerFallbackValue(const PickOnMapRetried()));

  setUp(() {
    bloc = _MockPick();
    when(() => bloc.state).thenReturn(
      const PickOnMapState(
        status: PickOnMapStatus.success,
        center: pin,
        place: centaurus,
      ),
    );
  });

  Widget view({
    PlaceTarget target = PlaceTarget.dropoff,
    Coordinates? distanceOrigin,
  }) => BlocProvider<PickOnMapBloc>.value(
    value: bloc,
    child: PickOnMapView(
      target: target,
      initialCenter: pin,
      currentPosition: blueArea,
      distanceOrigin: distanceOrigin,
      tileProvider: FakeTileProvider(),
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    PlaceTarget target = PlaceTarget.dropoff,
    Coordinates? distanceOrigin,
    bool dark = false,
    double textScale = 1,
  }) async {
    await tester.pumpLocalized(
      view(target: target, distanceOrigin: distanceOrigin),
      dark: dark,
      textScale: textScale,
    );
    await tester.pump();
  }

  testWidgets('shows the banner, the pin and the found address', (
    tester,
  ) async {
    await pump(tester, distanceOrigin: blueArea);

    expect(find.text('Move the map to place the pin'), findsOneWidget);
    expect(find.byType(LocationPin), findsOneWidget);
    expect(find.text('DROP-OFF'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.textContaining('Jinnah Avenue, F-8/4 · '), findsOneWidget);
    expect(find.textContaining(' away'), findsOneWidget);
    expect(find.text('Confirm drop-off'), findsOneWidget);
  });

  testWidgets('the label and button follow the target', (tester) async {
    await pump(tester, target: PlaceTarget.home);

    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('Set as Home'), findsOneWidget);
  });

  testWidgets('confirm is disabled while the map moves', (tester) async {
    when(() => bloc.state).thenReturn(
      const PickOnMapState(status: PickOnMapStatus.moving, center: pin),
    );
    await pump(tester);

    expect(find.text('Finding address…'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a failed lookup can still be confirmed and retried', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      const PickOnMapState(
        status: PickOnMapStatus.failure,
        center: pin,
        failure: NetworkFailure(),
      ),
    );
    await pump(tester);

    expect(find.text('Pinned location'), findsOneWidget);
    expect(find.text('Address unavailable'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    await tester.tap(find.byTooltip('Try again'));
    verify(() => bloc.add(const PickOnMapRetried())).called(1);
  });

  testWidgets('confirming pops with the place at the pin', (tester) async {
    Place? result;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('caller')),
        ),
        GoRoute(path: '/pick', builder: (_, _) => view()),
      ],
    );
    await tester.pumpLocalizedRouter(router);
    router.push<Place>('/pick').then((place) => result = place);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm drop-off'));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(result?.name, 'Centaurus Mall');
    expect(result?.coordinates, pin);
  });

  testWidgets('confirming twice does not pop another route', (
    tester,
  ) async {
    var pops = 0;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('caller')),
        ),
        GoRoute(
          path: '/middle',
          builder: (_, _) => const Scaffold(body: Text('middle')),
        ),
        GoRoute(path: '/pick', builder: (_, _) => view()),
      ],
    );
    await tester.pumpLocalizedRouter(router);
    router.push<void>('/middle');
    await tester.pumpAndSettle();
    router.push<Place>('/pick').then((_) => pops++);
    await tester.pumpAndSettle();

    final onPressed = tester
        .widget<FilledButton>(find.byType(FilledButton))
        .onPressed!;
    onPressed();
    onPressed();
    await tester.pumpAndSettle();

    expect(pops, 1);
    expect(find.text('middle'), findsOneWidget);
  });

  testWidgets('back pops with null', (tester) async {
    Object? result = 'unset';
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('caller')),
        ),
        GoRoute(path: '/pick', builder: (_, _) => view()),
      ],
    );
    await tester.pumpLocalizedRouter(router);
    router.push<Place>('/pick').then((place) => result = place);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('caller'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('no overflow in dark mode at 360dp and 1.3 text scale', (
    tester,
  ) async {
    await pump(
      tester,
      dark: true,
      textScale: 1.3,
      distanceOrigin: blueArea,
    );

    expect(tester.takeException(), isNull);
  });
}
