import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/services/place_query.dart';
import 'package:rydr/features/booking/domain/usecases/search_places.dart';
import 'package:rydr/features/booking/domain/usecases/search_places_params.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_state.dart';

/// Type-ahead place search. Only the latest query survives: an older request
/// that is still in flight is not aborted, but its answer is ignored.
class PlaceSearchBloc extends Bloc<PlaceSearchEvent, PlaceSearchState> {
  PlaceSearchBloc(
    this._searchPlaces, {
    this.debounce = const Duration(milliseconds: 300),
  }) : super(const PlaceSearchState()) {
    // One restartable handler, so the newest event of either kind cancels
    // older work, including a slow retry.
    on<PlaceSearchEvent>(
      (event, emit) => switch (event) {
        PlaceSearchQueryChanged() => _onQuery(event, emit),
        PlaceSearchRetried() => _onRetry(event, emit),
      },
      transformer: restartable(),
    );
  }

  final SearchPlaces _searchPlaces;
  final Duration debounce;

  Coordinates? _near;

  Future<void> _onQuery(
    PlaceSearchQueryChanged event,
    Emitter<PlaceSearchState> emit,
  ) async {
    final query = PlaceQuery.normalize(event.query);
    _near = event.near;
    if (!PlaceQuery.isSearchable(query)) {
      emit(PlaceSearchState(query: query));
      return;
    }
    emit(PlaceSearchState(status: PlaceSearchStatus.loading, query: query));
    await Future<void>.delayed(debounce);
    if (emit.isDone) return;
    await _search(query, event.near, emit);
  }

  Future<void> _onRetry(
    PlaceSearchRetried event,
    Emitter<PlaceSearchState> emit,
  ) async {
    final near = _near;
    if (near == null || !PlaceQuery.isSearchable(state.query)) return;
    emit(
      PlaceSearchState(status: PlaceSearchStatus.loading, query: state.query),
    );
    await _search(state.query, near, emit);
  }

  Future<void> _search(
    String query,
    Coordinates near,
    Emitter<PlaceSearchState> emit,
  ) async {
    final result = await _searchPlaces(
      SearchPlacesParams(query: query, near: near),
    );
    if (emit.isDone) return;
    emit(switch (result) {
      Ok(:final value) => PlaceSearchState(
        status: value.isEmpty
            ? PlaceSearchStatus.empty
            : PlaceSearchStatus.success,
        query: query,
        results: value,
      ),
      Err(:final failure) => PlaceSearchState(
        status: PlaceSearchStatus.failure,
        query: query,
        failure: failure,
      ),
    });
  }
}
