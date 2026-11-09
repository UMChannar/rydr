import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

/// Follows one ride document. Every change to the ride, whoever makes it,
/// arrives through this stream.
class RideBloc extends Bloc<RideEvent, RideState> {
  RideBloc(this._watchRide) : super(const RideState()) {
    on<RideSubscriptionRequested>(_onSubscribe, transformer: restartable());
  }

  final WatchRide _watchRide;

  Future<void> _onSubscribe(
    RideSubscriptionRequested event,
    Emitter<RideState> emit,
  ) async {
    emit(state.copyWith(status: RideViewStatus.loading));
    await emit.forEach<Result<Ride?>>(
      _watchRide(event.rideId),
      onData: (result) => switch (result) {
        Ok(value: final ride?) => state.copyWith(
          status: RideViewStatus.success,
          ride: ride,
        ),
        Ok() => state.copyWith(status: RideViewStatus.empty, clearRide: true),
        Err(:final failure) => state.copyWith(
          status: RideViewStatus.failure,
          failure: failure,
        ),
      },
    );
  }
}
