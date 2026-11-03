import 'package:equatable/equatable.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';

/// The trip being planned. Route, fares and ride types join it in the next
/// milestone.
final class BookingState extends Equatable {
  const BookingState({
    this.currentPosition,
    this.pickup,
    this.pickupSource = PickupSource.currentLocation,
    this.pickupAddressStatus = PickupAddressStatus.idle,
    this.dropoff,
    this.failure,
  });

  /// The rider's latest GPS fix, or null without one.
  final Coordinates? currentPosition;

  /// While [pickupSource] is current location this is the GPS point; its name
  /// and address stay empty until reverse geocoding answers.
  final Place? pickup;
  final PickupSource pickupSource;

  /// Whether the address of a current-location pickup is being looked up,
  /// was found or could not be found.
  final PickupAddressStatus pickupAddressStatus;
  final Place? dropoff;
  final Failure? failure;

  /// Where searches are biased: pickup, else the GPS fix, else the city.
  Coordinates get searchOrigin =>
      pickup?.coordinates ?? currentPosition ?? AppConstants.defaultMapCenter;

  /// Whether choosing a place for [target] leaves both pickup and drop-off
  /// set, so the search screen can close.
  bool completesWith(PlaceTarget target) => switch (target) {
    PlaceTarget.pickup => dropoff != null,
    PlaceTarget.dropoff => pickup != null,
    PlaceTarget.home || PlaceTarget.work => true,
  };

  /// Where the map pin starts when picking a place for [target].
  Coordinates initialPinFor(PlaceTarget target) => switch (target) {
    PlaceTarget.pickup =>
      pickup?.coordinates ?? currentPosition ?? AppConstants.defaultMapCenter,
    PlaceTarget.dropoff => dropoff?.coordinates ?? searchOrigin,
    PlaceTarget.home || PlaceTarget.work => searchOrigin,
  };

  /// Omitting [failure] clears it. [clearPickup] and [clearDropoff] drop the
  /// place.
  BookingState copyWith({
    Coordinates? currentPosition,
    Place? pickup,
    bool clearPickup = false,
    PickupSource? pickupSource,
    PickupAddressStatus? pickupAddressStatus,
    Place? dropoff,
    bool clearDropoff = false,
    Failure? failure,
  }) => BookingState(
    currentPosition: currentPosition ?? this.currentPosition,
    pickup: clearPickup ? null : (pickup ?? this.pickup),
    pickupSource: pickupSource ?? this.pickupSource,
    pickupAddressStatus: pickupAddressStatus ?? this.pickupAddressStatus,
    dropoff: clearDropoff ? null : (dropoff ?? this.dropoff),
    failure: failure,
  );

  @override
  List<Object?> get props => [
    currentPosition,
    pickup,
    pickupSource,
    pickupAddressStatus,
    dropoff,
    failure,
  ];
}
