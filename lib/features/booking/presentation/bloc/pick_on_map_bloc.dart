import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_state.dart';

/// Names the point under the map pin once the map stops moving.
class PickOnMapBloc extends Bloc<PickOnMapEvent, PickOnMapState> {
  PickOnMapBloc(
    this._reverseGeocode, {
    this.settle = const Duration(milliseconds: 600),
  }) : super(const PickOnMapState()) {
    // One restartable handler, so a newer pin move cancels a slow retry.
    on<PickOnMapEvent>(
      (event, emit) => switch (event) {
        PickOnMapCenterChanged() => _onCenter(event, emit),
        PickOnMapRetried() => _onRetry(event, emit),
      },
      transformer: restartable(),
    );
  }

  final ReverseGeocode _reverseGeocode;

  /// How long the map must stay still before the address is looked up.
  final Duration settle;

  Future<void> _onCenter(
    PickOnMapCenterChanged event,
    Emitter<PickOnMapState> emit,
  ) async {
    emit(PickOnMapState(status: PickOnMapStatus.moving, center: event.center));
    await Future<void>.delayed(settle);
    if (emit.isDone) return;
    await _lookUp(event.center, emit);
  }

  Future<void> _onRetry(
    PickOnMapRetried event,
    Emitter<PickOnMapState> emit,
  ) async {
    final center = state.center;
    if (center == null) return;
    await _lookUp(center, emit);
  }

  Future<void> _lookUp(Coordinates center, Emitter<PickOnMapState> emit) async {
    emit(PickOnMapState(status: PickOnMapStatus.loading, center: center));
    final result = await _reverseGeocode(center);
    if (emit.isDone) return;
    emit(switch (result) {
      Ok(:final value) => PickOnMapState(
        status: PickOnMapStatus.success,
        center: center,
        place: value,
      ),
      Err(:final failure) => PickOnMapState(
        status: PickOnMapStatus.failure,
        center: center,
        failure: failure,
      ),
    });
  }
}
