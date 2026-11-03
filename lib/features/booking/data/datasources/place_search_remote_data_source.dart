import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

abstract interface class PlaceSearchRemoteDataSource {
  /// Throws [NetworkException] or [ServerException].
  Future<List<PlaceModel>> search(
    String query, {
    required Coordinates near,
    int limit = 8,
  });
}
