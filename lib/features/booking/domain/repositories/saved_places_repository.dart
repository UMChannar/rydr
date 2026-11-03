import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

abstract interface class SavedPlacesRepository {
  Stream<Result<List<SavedPlace>>> watchSavedPlaces();

  /// Sets the [kind] slot to [place], replacing what was there.
  Future<Result<void>> savePlace(SavedPlaceKind kind, Place place);

  /// Most recently used first.
  Stream<Result<List<Place>>> watchRecentPlaces();

  Future<Result<void>> addRecentPlace(Place place);
}
