import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';

class NearbyDriversBloc extends Bloc<NearbyDriversEvent, NearbyDriversState> {
  NearbyDriversBloc(this._watchNearbyDrivers)
    : super(const NearbyDriversState()) {
    on<NearbyDriversSubscriptionRequested>(
      _onSubscribe,
      transformer: restartable(),
    );
  }

  final WatchNearbyDrivers _watchNearbyDrivers;

  Future<void> _onSubscribe(
    NearbyDriversSubscriptionRequested event,
    Emitter<NearbyDriversState> emit,
  ) async {
    // Old drivers stay visible while the new subscription loads.
    emit(
      state.copyWith(
        status: NearbyDriversStatus.loading,
        center: event.center,
      ),
    );
    await emit.forEach<Result<List<NearbyDriver>>>(
      _watchNearbyDrivers(event.center),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty
              ? NearbyDriversStatus.empty
              : NearbyDriversStatus.success,
          drivers: value,
        ),
        Err(:final failure) => state.copyWith(
          status: NearbyDriversStatus.failure,
          failure: failure,
        ),
      },
    );
  }
}
