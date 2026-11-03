import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

    PlaceShortcutsStatus loadedStatus() => savedLoaded && recentsLoaded
        ? PlaceShortcutsStatus.success
        : PlaceShortcutsStatus.loading;

    PlaceShortcutsState onSaved(Result<List<SavedPlace>> result) {
      switch (result) {
        case Ok(:final value):
          savedLoaded = true;
          return _withSaved(value, loadedStatus());
        case Err(:final failure):
          return state.copyWith(
            status: PlaceShortcutsStatus.failure,
            failure: failure,
          );
      }
    }

    PlaceShortcutsState onRecents(Result<List<Place>> result) {
      switch (result) {
        case Ok(:final value):
          recentsLoaded = true;
          return state.copyWith(status: loadedStatus(), recents: value);
        case Err(:final failure):
          return state.copyWith(
            status: PlaceShortcutsStatus.failure,
            failure: failure,
          );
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

  PlaceShortcutsState _withSaved(
    List<SavedPlace> saved,
    PlaceShortcutsStatus status,
  ) {
    SavedPlace? slot(SavedPlaceKind kind) {
      for (final item in saved) {
        if (item.kind == kind) return item;
      }
      return null;
    }

    final home = slot(SavedPlaceKind.home);
    final work = slot(SavedPlaceKind.work);
    return state.copyWith(
      status: status,
      home: home,
      clearHome: home == null,
      work: work,
      clearWork: work == null,
    );
  }
}
