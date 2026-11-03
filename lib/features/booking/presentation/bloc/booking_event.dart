import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';

sealed class BookingEvent extends Equatable {
  const BookingEvent();
}

/// The rider's GPS position changed.
final class BookingCurrentPositionChanged extends BookingEvent {
  const BookingCurrentPositionChanged(this.position);

  final Coordinates position;

  @override
  List<Object?> get props => [position];
}

/// The rider picked [place] for [target] (a search result, a recent place or a
/// map pin).
final class BookingPlaceChosen extends BookingEvent {
  const BookingPlaceChosen(this.target, this.place);

  final PlaceTarget target;
  final Place place;

  @override
  List<Object?> get props => [target, place];
}

/// Pickup goes back to following the rider's GPS.
final class BookingPickupReset extends BookingEvent {
  const BookingPickupReset();

  @override
  List<Object?> get props => [];
}

/// Drops the whole draft: no drop-off, pickup follows GPS again.
final class BookingCleared extends BookingEvent {
  const BookingCleared();

  @override
  List<Object?> get props => [];
}

/// Internal: the address lookup started for [position] finished. [lookupId]
/// lets the bloc ignore answers that a newer lookup has overtaken.
final class BookingPickupAddressResolved extends BookingEvent {
  const BookingPickupAddressResolved(this.lookupId, this.position, this.result);

  final int lookupId;
  final Coordinates position;
  final Result<Place> result;

  @override
  List<Object?> get props => [lookupId, position, result];
}
