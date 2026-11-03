import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/widgets/place_search_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../../booking_fixtures.dart';

class _MockBooking extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

class _MockSearch extends MockBloc<PlaceSearchEvent, PlaceSearchState>
    implements PlaceSearchBloc {}

class _MockShortcuts extends MockBloc<PlaceShortcutsEvent, PlaceShortcutsState>
    implements PlaceShortcutsBloc {}

void main() {
  late _MockBooking booking;
  late _MockSearch search;
  late _MockShortcuts shortcuts;

  const here = Coordinates(33.7, 73.05);
  const resolvedPickup = Place(
    id: BookingBloc.currentPlaceId,
    name: 'Kohsar Market',
    address: '',
    coordinates: here,
  );

  setUpAll(() {
    registerFallbackValue(const BookingCleared());
    registerFallbackValue(const PlaceSearchRetried());
    registerFallbackValue(const PlaceShortcutsSubscriptionRequested());
  });

  setUp(() {
    booking = _MockBooking();
    search = _MockSearch();
    shortcuts = _MockShortcuts();
    when(() => booking.state).thenReturn(
      const BookingState(currentPosition: here, pickup: resolvedPickup),
    );
    when(() => search.state).thenReturn(const PlaceSearchState());
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.success,
        recents: [faisalMosque],
      ),
    );
  });

  Widget scope(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<BookingBloc>.value(value: booking),
      BlocProvider<PlaceSearchBloc>.value(value: search),
      BlocProvider<PlaceShortcutsBloc>.value(value: shortcuts),
    ],
    child: child,
  );

  Future<void> pump(
    WidgetTester tester, {
    PlaceTarget target = PlaceTarget.dropoff,
    bool dark = false,
    double textScale = 1,
  }) async {
    await tester.pumpLocalized(
      scope(PlaceSearchView(target: target)),
      dark: dark,
      textScale: textScale,
    );
    await tester.pump();
  }

  Finder dropoffField() => find.bySemanticsLabel('Drop-off');

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField).last, text);
    await tester.pump();
  }

  testWidgets('shows the route fields, chips and recent places', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Current location'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Choose on map'), findsOneWidget);
    expect(find.text('RECENT'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(dropoffField(), findsOneWidget);
  });

  testWidgets('recents loading shows the skeleton', (tester) async {
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(status: PlaceShortcutsStatus.loading),
    );
    await pump(tester);

    expect(find.bySemanticsLabel('Searching for places'), findsOneWidget);
    expect(find.text('RECENT'), findsNothing);
  });

  testWidgets('recents failure shows a retry', (tester) async {
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.failure,
        failure: CacheFailure(),
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Try again'));

    verify(
      () => shortcuts.add(const PlaceShortcutsSubscriptionRequested()),
    ).called(1);
  });

  testWidgets('typing asks the search bloc, biased to the pickup', (
    tester,
  ) async {
    await pump(tester);

    await type(tester, 'cen');

    verify(
      () => search.add(const PlaceSearchQueryChanged('cen', near: here)),
    ).called(1);
  });

  testWidgets('loading shows the skeleton', (tester) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(status: PlaceSearchStatus.loading, query: 'cen'),
    );
    await pump(tester);
    await type(tester, 'cen');

    expect(find.bySemanticsLabel('Searching for places'), findsOneWidget);
  });

  testWidgets('results show names with the match in bold and distances', (
    tester,
  ) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(
        status: PlaceSearchStatus.success,
        query: 'cent',
        results: [centaurus],
      ),
    );
    await pump(tester);
    await type(tester, 'cent');

    expect(find.text('RESULTS'), findsOneWidget);
    expect(find.text('Jinnah Avenue, F-8/4'), findsOneWidget);
    expect(find.text('900 m'), findsOneWidget);
    final name = tester.widget<RichText>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText() == 'Centaurus Mall',
        ),
      ),
    );
    final root = (name.text as TextSpan).children!.single as TextSpan;
    final spans = root.children!.cast<TextSpan>();
    expect(spans[1].text, 'Cent');
    expect(spans[1].style?.fontWeight, FontWeight.w800);
  });

  testWidgets('no results shows the empty message', (tester) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(status: PlaceSearchStatus.empty, query: 'zzz'),
    );
    await pump(tester);
    await type(tester, 'zzz');

    expect(find.text('No places found'), findsOneWidget);
  });

  testWidgets('an error shows its message and Retry asks again', (
    tester,
  ) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(
        status: PlaceSearchStatus.failure,
        query: 'cen',
        failure: NetworkFailure(),
      ),
    );
    await pump(tester);
    await type(tester, 'cen');

    expect(find.text(const NetworkFailure().message), findsOneWidget);
    await tester.tap(find.text('Try again'));

    verify(() => search.add(const PlaceSearchRetried())).called(1);
  });

  testWidgets('a short query keeps showing recents, not results', (
    tester,
  ) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(status: PlaceSearchStatus.success, query: 'c'),
    );
    await pump(tester);
    await type(tester, 'c');

    expect(find.text('RECENT'), findsOneWidget);
    expect(find.text('RESULTS'), findsNothing);
  });

  testWidgets('without a fix the pickup field is empty, not Current location', (
    tester,
  ) async {
    when(() => booking.state).thenReturn(const BookingState());
    await pump(tester);

    expect(find.text('Current location'), findsNothing);
    final pickupField = tester.widget<TextField>(find.byType(TextField).first);
    expect(pickupField.controller!.text, isEmpty);
    expect(find.text('Search pickup'), findsWidgets);
  });

  testWidgets('focusing the pickup offers the current location', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byType(TextField).first);
    await tester.pump();

    expect(find.text('Use current location'), findsOneWidget);
  });

  testWidgets('the clear button empties the field', (tester) async {
    await pump(tester);
    await type(tester, 'cen');

    await tester.tap(find.byTooltip('Clear').last);
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      isEmpty,
    );
  });

  group('choosing a place', () {
    late GoRouter router;

    Future<void> open(
      WidgetTester tester, {
      PlaceTarget target = PlaceTarget.dropoff,
    }) async {
      router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('home screen')),
          ),
          GoRoute(
            path: '/rider/search/:target',
            builder: (_, state) => PlaceSearchView(
              target: PlaceTarget.tryParse(state.pathParameters['target'])!,
            ),
          ),
        ],
      );
      await tester.pumpLocalizedRouter(router, wrap: scope);
      unawaitedPush(router, '/rider/search/${target.pathSegment}');
      await tester.pumpAndSettle();
    }

    setUp(() {
      when(() => search.state).thenReturn(
        const PlaceSearchState(
          status: PlaceSearchStatus.success,
          query: 'cen',
          results: [centaurus],
        ),
      );
    });

    testWidgets('a drop-off with a pickup is chosen and the screen closes', (
      tester,
    ) async {
      await open(tester);
      await type(tester, 'cen');

      await tester.tap(find.text('Jinnah Avenue, F-8/4'));
      await tester.pumpAndSettle();

      verify(
        () => booking.add(
          const BookingPlaceChosen(PlaceTarget.dropoff, centaurus),
        ),
      ).called(1);
      expect(find.text('home screen'), findsOneWidget);
    });

    testWidgets('Home and Work close right after choosing', (tester) async {
      await open(tester, target: PlaceTarget.home);
      await type(tester, 'cen');

      await tester.tap(find.text('Jinnah Avenue, F-8/4'));
      await tester.pumpAndSettle();

      verify(
        () =>
            booking.add(const BookingPlaceChosen(PlaceTarget.home, centaurus)),
      ).called(1);
      expect(find.text('home screen'), findsOneWidget);
    });

    testWidgets('without a pickup the screen moves on to the pickup field', (
      tester,
    ) async {
      when(() => booking.state).thenReturn(
        const BookingState(),
      );
      await open(tester);
      await type(tester, 'cen');

      await tester.tap(find.text('Jinnah Avenue, F-8/4'));
      await tester.pumpAndSettle();

      verify(
        () => booking.add(
          const BookingPlaceChosen(PlaceTarget.dropoff, centaurus),
        ),
      ).called(1);
      expect(find.text('home screen'), findsNothing);
      final pickupField = tester.widget<TextField>(
        find.byType(TextField).first,
      );
      expect(pickupField.focusNode!.hasFocus, isTrue);
    });

    testWidgets('a chosen pickup that completes the trip closes', (
      tester,
    ) async {
      when(() => booking.state).thenReturn(
        const BookingState(
          dropoff: faisalMosque,
          pickupSource: PickupSource.chosen,
        ),
      );
      await open(tester, target: PlaceTarget.pickup);
      await type(tester, 'cen');
      await tester.enterText(find.byType(TextField).first, 'cen');
      await tester.pump();

      await tester.tap(find.text('Jinnah Avenue, F-8/4'));
      await tester.pumpAndSettle();

      verify(
        () => booking.add(
          const BookingPlaceChosen(PlaceTarget.pickup, centaurus),
        ),
      ).called(1);
      expect(find.text('home screen'), findsOneWidget);
    });

    testWidgets('a set Home chip picks its place', (tester) async {
      when(() => shortcuts.state).thenReturn(
        const PlaceShortcutsState(
          status: PlaceShortcutsStatus.success,
          home: SavedPlace(
            id: 'h',
            kind: SavedPlaceKind.home,
            place: faisalMosque,
          ),
        ),
      );
      await open(tester);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      verify(
        () => booking.add(
          const BookingPlaceChosen(PlaceTarget.dropoff, faisalMosque),
        ),
      ).called(1);
      expect(find.text('home screen'), findsOneWidget);
    });

    testWidgets('an unset Home chip opens the search for Home', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/rider/search/home',
      );
    });
  });

  testWidgets('no overflow in dark mode at 360dp and 1.3 text scale', (
    tester,
  ) async {
    when(() => search.state).thenReturn(
      const PlaceSearchState(
        status: PlaceSearchStatus.success,
        query: 'cent',
        results: [centaurus, faisalMosque],
      ),
    );
    await pump(tester, dark: true, textScale: 1.3);
    await type(tester, 'cent');

    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow with recents at 1.3 text scale', (tester) async {
    await pump(tester, textScale: 1.3);

    expect(tester.takeException(), isNull);
  });
}

void unawaitedPush(GoRouter router, String location) {
  router.push<Object?>(location);
}
