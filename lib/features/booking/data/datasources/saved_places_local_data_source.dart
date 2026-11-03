import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/data/models/saved_place_model.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

abstract interface class SavedPlacesLocalDataSource {
  Stream<List<SavedPlaceModel>> watchSavedPlaces();

  /// Sets the [kind] slot, keeping its row (and `created_at`) if it exists.
  Future<void> upsertSavedPlace(SavedPlaceKind kind, PlaceModel place);

  /// Most recently used first.
  Stream<List<PlaceModel>> watchRecentPlaces();

  /// Moves [place] to the top and trims the list to the newest 10.
  Future<void> addRecentPlace(PlaceModel place);
}
