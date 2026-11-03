import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

abstract interface class PlacesRepository {
  /// Places matching [query], biased towards [near].
  Future<Result<List<Place>>> search(
    String query, {
    required Coordinates near,
  });

  /// The address at [coordinates]; the returned place keeps those coordinates.
  Future<Result<Place>> reverseGeocode(Coordinates coordinates);
}
