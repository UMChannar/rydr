import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

abstract interface class ReverseGeocodingRemoteDataSource {
  /// Throws [NetworkException] or [ServerException]. The returned model keeps
  /// the requested coordinates.
  Future<PlaceModel> reverse(Coordinates coordinates);
}
