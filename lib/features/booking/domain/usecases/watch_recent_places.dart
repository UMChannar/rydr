import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';

class WatchRecentPlaces implements StreamUseCase<List<Place>, NoParams> {
  const WatchRecentPlaces(this._repository);

  final SavedPlacesRepository _repository;

  @override
  Stream<Result<List<Place>>> call(NoParams params) =>
      _repository.watchRecentPlaces();
}
