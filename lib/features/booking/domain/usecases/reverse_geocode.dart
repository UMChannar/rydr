import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';

class ReverseGeocode implements UseCase<Place, Coordinates> {
  const ReverseGeocode(this._repository);

  final PlacesRepository _repository;

  @override
  Future<Result<Place>> call(Coordinates params) =>
      _repository.reverseGeocode(params);
}
