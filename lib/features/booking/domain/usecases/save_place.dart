import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';
import 'package:rydr/features/booking/domain/usecases/save_place_params.dart';

class SavePlace implements UseCase<void, SavePlaceParams> {
  const SavePlace(this._repository);

  final SavedPlacesRepository _repository;

  @override
  Future<Result<void>> call(SavePlaceParams params) =>
      _repository.savePlace(params.kind, params.place);
}
