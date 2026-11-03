import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/usecases/watch_recent_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_saved_places.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';

/// Saved Home and Work plus recent destinations, for the home sheet and the
/// search page. Scoped to the rider shell so both read the same data.
class PlaceShortcutsBloc
    extends Bloc<PlaceShortcutsEvent, PlaceShortcutsState> {
  PlaceShortcutsBloc(this._watchSaved, this._watchRecents)
    : super(const PlaceShortcutsState()) {
    on<PlaceShortcutsSubscriptionRequested>(
      _onSubscribe,
      transformer: restartable(),
    );
  }

  final WatchSavedPlaces _watchSaved;
  final WatchRecentPlaces _watchRecents;

  Future<void> _onSubscribe(
    PlaceShortcutsSubscriptionRequested event,
    Emitter<PlaceShortcutsState> emit,
  ) async {
    emit(state.copyWith(status: PlaceShortcutsStatus.loading));
    var savedLoaded = false;
    var recentsLoaded = false;
    Failure? savedFailure;
    Failure? recentsFailure;

    // Status comes from both streams' latest results, so one stream's data
    // never hides the other's failure or loading.
    PlaceShortcutsState derive(PlaceShortcutsState next) {
      final failure = savedFailure ?? recentsFailure;
      return next.copyWith(
        status: failure != null
            ? PlaceShortcutsStatus.failure
            : savedLoaded && recentsLoaded
            ? PlaceShortcutsStatus.success
            : PlaceShortcutsStatus.loading,
        failure: failure,
      );
    }

    PlaceShortcutsState onSaved(Result<List<SavedPlace>> result) {
      switch (result) {
        case Ok(:final value):
          savedLoaded = true;
          savedFailure = null;
          return derive(_withSaved(value));
        case Err(:final failure):
          savedFailure = failure;
          return derive(state);
      }
    }

    PlaceShortcutsState onRecents(Result<List<Place>> result) {
      switch (result) {
        case Ok(:final value):
          recentsLoaded = true;
          recentsFailure = null;
          return derive(state.copyWith(recents: value));
        case Err(:final failure):
          recentsFailure = failure;
          return derive(state);
      }
    }

    await Future.wait([
      emit.forEach<Result<List<SavedPlace>>>(
        _watchSaved(const NoParams()),
        onData: onSaved,
      ),
      emit.forEach<Result<List<Place>>>(
        _watchRecents(const NoParams()),
        onData: onRecents,
      ),
    ]);
  }

  PlaceShortcutsState _withSaved(List<SavedPlace> saved) {
    SavedPlace? slot(SavedPlaceKind kind) {
      for (final item in saved) {
        if (item.kind == kind) return item;
      }
      return null;
    }

    final home = slot(SavedPlaceKind.home);
    final work = slot(SavedPlaceKind.work);
    return state.copyWith(
      home: home,
      clearHome: home == null,
      work: work,
      clearWork: work == null,
    );
  }
}
