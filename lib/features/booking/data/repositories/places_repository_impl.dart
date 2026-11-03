import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  const PlacesRepositoryImpl({
    required this._search,
    required this._reverse,
    required this._logger,
  });

  final PlaceSearchRemoteDataSource _search;
  final ReverseGeocodingRemoteDataSource _reverse;
  final AppLogger _logger;

  @override
  Future<Result<List<Place>>> search(
    String query, {
    required Coordinates near,
  }) => guard(() async {
    final models = await _search.search(query, near: near);
    return [for (final model in models) model.toEntity()];
  }, logger: _logger);

  @override
  Future<Result<Place>> reverseGeocode(Coordinates coordinates) => guard(
    () async => (await _reverse.reverse(coordinates)).toEntity(),
    logger: _logger,
  );
}
