import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';
import 'package:rydr/features/booking/domain/services/place_query.dart';
import 'package:rydr/features/booking/domain/usecases/search_places_params.dart';

class SearchPlaces implements UseCase<List<Place>, SearchPlacesParams> {
  const SearchPlaces(this._repository);

  final PlacesRepository _repository;

  /// A query that is too short returns no places without calling the repository.
  @override
  Future<Result<List<Place>>> call(SearchPlacesParams params) {
    final query = PlaceQuery.normalize(params.query);
    if (!PlaceQuery.isSearchable(query)) {
      return Future.value(const Ok(<Place>[]));
    }
    return _repository.search(query, near: params.near);
  }
}
