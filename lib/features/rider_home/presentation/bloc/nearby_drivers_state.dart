import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

enum NearbyDriversStatus { initial, loading, success, empty, failure }

final class NearbyDriversState extends Equatable {
  const NearbyDriversState({
    this.status = NearbyDriversStatus.initial,
    this.drivers = const [],
    this.failure,
    this.center,
  });

  final NearbyDriversStatus status;
  final List<NearbyDriver> drivers;
  final Failure? failure;

  /// The centre the current subscription follows.
  final Coordinates? center;

  /// Omitting [failure] clears it.
  NearbyDriversState copyWith({
    NearbyDriversStatus? status,
    List<NearbyDriver>? drivers,
    Failure? failure,
    Coordinates? center,
  }) => NearbyDriversState(
    status: status ?? this.status,
    drivers: drivers ?? this.drivers,
    failure: failure,
    center: center ?? this.center,
  );

  @override
  List<Object?> get props => [status, drivers, failure, center];
}
