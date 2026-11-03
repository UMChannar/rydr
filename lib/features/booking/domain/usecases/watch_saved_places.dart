import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';

class WatchSavedPlaces implements StreamUseCase<List<SavedPlace>, NoParams> {
  const WatchSavedPlaces(this._repository);

  final SavedPlacesRepository _repository;

  @override
  Stream<Result<List<SavedPlace>>> call(NoParams params) =>
      _repository.watchSavedPlaces();
}
