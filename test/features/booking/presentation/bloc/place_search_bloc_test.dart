import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/usecases/search_places.dart';
import 'package:rydr/features/booking/domain/usecases/search_places_params.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_state.dart';

import '../../booking_fixtures.dart';

class _MockSearch extends Mock implements SearchPlaces {}

void main() {
  late _MockSearch search;
  const debounce = Duration(milliseconds: 20);
  const settle = Duration(milliseconds: 80);

  setUpAll(
    () => registerFallbackValue(
      const SearchPlacesParams(query: '', near: blueArea),
    ),
  );

  setUp(() {
    search = _MockSearch();
    when(() => search(any())).thenAnswer((_) async => const Ok([centaurus]));
  });

  PlaceSearchBloc build() => PlaceSearchBloc(search, debounce: debounce);

  SearchPlacesParams params(String query) =>
      SearchPlacesParams(query: query, near: blueArea);

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'a query loads then shows results',
    build: build,
    act: (bloc) => bloc.add(
      const PlaceSearchQueryChanged('  cen ', near: blueArea),
    ),
    wait: settle,
    expect: () => [
      const PlaceSearchState(
        status: PlaceSearchStatus.loading,
        query: 'cen',
      ),
      const PlaceSearchState(
        status: PlaceSearchStatus.success,
        query: 'cen',
        results: [centaurus],
      ),
    ],
    verify: (_) => verify(() => search(params('cen'))).called(1),
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'a short query goes back to initial at once without searching',
    build: build,
    act: (bloc) => bloc.add(const PlaceSearchQueryChanged('a', near: blueArea)),
    expect: () => [const PlaceSearchState(query: 'a')],
    verify: (_) => verifyNever(() => search(any())),
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'clearing the field cancels a pending search',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceSearchQueryChanged('cent', near: blueArea));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      bloc.add(const PlaceSearchQueryChanged('c', near: blueArea));
    },
    wait: settle,
    verify: (bloc) {
      verifyNever(() => search(any()));
      expect(bloc.state, const PlaceSearchState(query: 'c'));
    },
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'rapid typing searches only the last query',
    build: build,
    act: (bloc) {
      bloc
        ..add(const PlaceSearchQueryChanged('ce', near: blueArea))
        ..add(const PlaceSearchQueryChanged('cen', near: blueArea))
        ..add(const PlaceSearchQueryChanged('cent', near: blueArea));
    },
    wait: settle,
    verify: (bloc) {
      verify(() => search(params('cent'))).called(1);
      verifyNever(() => search(params('ce')));
      verifyNever(() => search(params('cen')));
      expect(bloc.state.status, PlaceSearchStatus.success);
      expect(bloc.state.query, 'cent');
    },
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'a slow answer to an old query is ignored',
    build: () {
      when(() => search(params('ce'))).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        return const Ok([faisalMosque]);
      });
      return build();
    },
    act: (bloc) async {
      bloc.add(const PlaceSearchQueryChanged('ce', near: blueArea));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      bloc.add(const PlaceSearchQueryChanged('cen', near: blueArea));
    },
    wait: const Duration(milliseconds: 200),
    verify: (bloc) {
      expect(bloc.state.query, 'cen');
      expect(bloc.state.results, [centaurus]);
    },
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'no matches is the empty status',
    setUp: () =>
        when(() => search(any())).thenAnswer((_) async => const Ok([])),
    build: build,
    act: (bloc) =>
        bloc.add(const PlaceSearchQueryChanged('zzz', near: blueArea)),
    wait: settle,
    expect: () => [
      const PlaceSearchState(
        status: PlaceSearchStatus.loading,
        query: 'zzz',
      ),
      const PlaceSearchState(status: PlaceSearchStatus.empty, query: 'zzz'),
    ],
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'a failure is shown and Retry searches again',
    setUp: () {
      var calls = 0;
      when(() => search(any())).thenAnswer(
        (_) async =>
            ++calls == 1 ? const Err(NetworkFailure()) : const Ok([centaurus]),
      );
    },
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceSearchQueryChanged('cen', near: blueArea));
      await Future<void>.delayed(settle);
      bloc.add(const PlaceSearchRetried());
    },
    wait: settle,
    expect: () => [
      const PlaceSearchState(
        status: PlaceSearchStatus.loading,
        query: 'cen',
      ),
      const PlaceSearchState(
        status: PlaceSearchStatus.failure,
        query: 'cen',
        failure: NetworkFailure(),
      ),
      const PlaceSearchState(
        status: PlaceSearchStatus.loading,
        query: 'cen',
      ),
      const PlaceSearchState(
        status: PlaceSearchStatus.success,
        query: 'cen',
        results: [centaurus],
      ),
    ],
  );

  blocTest<PlaceSearchBloc, PlaceSearchState>(
    'Retry with nothing to retry does nothing',
    build: build,
    act: (bloc) => bloc.add(const PlaceSearchRetried()),
    expect: () => <PlaceSearchState>[],
  );

  group('a slow retry', () {
    Future<Completer<Result<List<Place>>>> failThenGateRetry(
      PlaceSearchBloc bloc,
    ) async {
      final gate = Completer<Result<List<Place>>>();
      var calls = 0;
      when(() => search(any())).thenAnswer((invocation) {
        final query =
            (invocation.positionalArguments.single as SearchPlacesParams).query;
        if (query == 'cent') return Future.value(const Ok([faisalMosque]));
        return ++calls == 1
            ? Future.value(const Err(NetworkFailure()))
            : gate.future;
      });
      bloc.add(const PlaceSearchQueryChanged('cen', near: blueArea));
      await Future<void>.delayed(settle);
      bloc.add(const PlaceSearchRetried());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return gate;
    }

    test('cannot overwrite a newer query', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final gate = await failThenGateRetry(bloc);

      bloc.add(const PlaceSearchQueryChanged('cent', near: blueArea));
      await Future<void>.delayed(settle);
      gate.complete(const Ok([centaurus]));
      await Future<void>.delayed(const Duration(milliseconds: 5));

      expect(
        bloc.state,
        const PlaceSearchState(
          status: PlaceSearchStatus.success,
          query: 'cent',
          results: [faisalMosque],
        ),
      );
    });

    test('cannot bring results back after the field is cleared', () async {
      final bloc = build();
      addTearDown(bloc.close);
      final gate = await failThenGateRetry(bloc);

      bloc.add(const PlaceSearchQueryChanged('', near: blueArea));
      await Future<void>.delayed(const Duration(milliseconds: 5));
      gate.complete(const Ok([centaurus]));
      await Future<void>.delayed(const Duration(milliseconds: 5));

      expect(bloc.state, const PlaceSearchState());
    });
  });
}
