import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

enum PickOnMapStatus { initial, moving, loading, success, failure }

final class PickOnMapState extends Equatable {
  const PickOnMapState({
    this.status = PickOnMapStatus.initial,
    this.center,
    this.place,
    this.failure,
  });

  final PickOnMapStatus status;

  /// The point under the pin.
  final Coordinates? center;

  /// The address found for [center], once [status] is success.
  final Place? place;
  final Failure? failure;

  bool get canConfirm => center != null && status != PickOnMapStatus.moving;

  /// The place to hand back: the found address, or [fallbackName] when the
  /// lookup failed or has not finished. The pin position always wins over any
  /// coordinates the address came with. Only call when [center] is set.
  Place placeForConfirm(String fallbackName) {
    final at = center!;
    final found = status == PickOnMapStatus.success ? place : null;
    return Place(
      id: Place.geoId(at),
      name: found?.name ?? fallbackName,
      address: found?.address ?? '',
      coordinates: at,
    );
  }

  @override
  List<Object?> get props => [status, center, place, failure];

  @override
  String toString() => 'PickOnMapState(${status.name})';
}
