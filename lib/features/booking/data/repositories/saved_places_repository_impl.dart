import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';

class SavedPlacesRepositoryImpl implements SavedPlacesRepository {
  const SavedPlacesRepositoryImpl({
    required this._local,
    required this._logger,
  });

  final SavedPlacesLocalDataSource _local;
  final AppLogger _logger;

  @override
  Stream<Result<List<SavedPlace>>> watchSavedPlaces() => guardStream(
    () => _local.watchSavedPlaces().map(
      (models) => [for (final model in models) model.toEntity()],
    ),
    logger: _logger,
  );

  @override
  Future<Result<void>> savePlace(SavedPlaceKind kind, Place place) => guard(
    () => _local.upsertSavedPlace(kind, PlaceModel.fromEntity(place)),
    logger: _logger,
  );

  @override
  Stream<Result<List<Place>>> watchRecentPlaces() => guardStream(
    () => _local.watchRecentPlaces().map(
      (models) => [for (final model in models) model.toEntity()],
    ),
    logger: _logger,
  );

  @override
  Future<Result<void>> addRecentPlace(Place place) => guard(
    () => _local.addRecentPlace(PlaceModel.fromEntity(place)),
    logger: _logger,
  );
}
