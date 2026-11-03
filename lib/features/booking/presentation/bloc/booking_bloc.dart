import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/usecases/add_recent_place.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/domain/usecases/save_place.dart';
import 'package:rydr/features/booking/domain/usecases/save_place_params.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';

/// The trip draft: pickup (GPS or chosen) and drop-off. Scoped to the rider
/// shell so the search and map-pick screens write into the same draft.
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(this._reverseGeocode, this._savePlace, this._addRecentPlace)
    : super(const BookingState()) {
    on<BookingCurrentPositionChanged>(_onPosition, transformer: restartable());
    on<BookingPlaceChosen>(_onChosen, transformer: sequential());
    on<BookingPickupReset>(_onPickupReset, transformer: restartable());
    on<BookingCleared>(_onCleared, transformer: restartable());
  }

  /// How far the rider must move before the pickup address is looked up again.
  static const double regeocodeMeters = 100;

  /// The id of the pickup while it follows GPS.
  static const currentPlaceId = 'current-location';

  final ReverseGeocode _reverseGeocode;
  final SavePlace _savePlace;
  final AddRecentPlace _addRecentPlace;

  /// Where the current-location address was last looked up, and its answer.
  Coordinates? _geocodedAt;
  Place? _resolved;

  Future<void> _onPosition(
    BookingCurrentPositionChanged event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(currentPosition: event.position));
    if (state.pickupSource == PickupSource.currentLocation) {
      await _followPosition(event.position, emit);
    }
  }

  Future<void> _onPickupReset(
    BookingPickupReset event,
    Emitter<BookingState> emit,
  ) => _resetPickup(emit);

  Future<void> _onCleared(
    BookingCleared event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(clearDropoff: true));
    await _resetPickup(emit);
  }

  Future<void> _resetPickup(Emitter<BookingState> emit) async {
    final position = state.currentPosition;
    if (position == null) {
      emit(
        state.copyWith(
          clearPickup: true,
          pickupSource: PickupSource.currentLocation,
        ),
      );
      return;
    }
    emit(state.copyWith(pickupSource: PickupSource.currentLocation));
    await _followPosition(position, emit);
  }

  /// Moves the pickup to [position] and, when the rider has moved far enough,
  /// looks up its address.
  Future<void> _followPosition(
    Coordinates position,
    Emitter<BookingState> emit,
  ) async {
    final geocodedAt = _geocodedAt;
    final needsLookup =
        geocodedAt == null ||
        GeoMath.distanceMeters(geocodedAt, position) >= regeocodeMeters;
    final known = needsLookup ? null : _resolved;
    emit(state.copyWith(pickup: _currentPlace(position, known)));
    if (!needsLookup) return;

    final result = await _reverseGeocode(position);
    // A newer fix, a manually chosen pickup or a reset overtook this lookup.
    if (emit.isDone || state.pickupSource != PickupSource.currentLocation) {
      return;
    }
    _geocodedAt = position;
    switch (result) {
      case Ok(:final value):
        _resolved = value;
        emit(
          state.copyWith(
            pickup: _currentPlace(state.currentPosition ?? position, value),
          ),
        );
      case Err():
        _resolved = null;
    }
  }

  Place _currentPlace(Coordinates position, Place? address) => Place(
    id: currentPlaceId,
    name: address?.name ?? '',
    address: address?.address ?? '',
    coordinates: position,
  );

  Future<void> _onChosen(
    BookingPlaceChosen event,
    Emitter<BookingState> emit,
  ) async {
    switch (event.target) {
      case PlaceTarget.pickup:
        emit(
          state.copyWith(
            pickup: event.place,
            pickupSource: PickupSource.chosen,
          ),
        );
      case PlaceTarget.dropoff:
        emit(state.copyWith(dropoff: event.place));
        // A failure is already logged by the repository and costs nothing
        // visible: the trip goes on without the recent entry.
        await _addRecentPlace(event.place);
      case PlaceTarget.home || PlaceTarget.work:
        final result = await _savePlace(
          SavePlaceParams(kind: event.target.savedKind!, place: event.place),
        );
        if (result case Err(:final failure)) {
          emit(state.copyWith(failure: failure));
        }
    }
  }
}
