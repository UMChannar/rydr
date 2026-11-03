import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

final class SavePlaceParams extends Equatable {
  const SavePlaceParams({required this.kind, required this.place});

  final SavedPlaceKind kind;
  final Place place;

  @override
  List<Object?> get props => [kind, place];

  @override
  String toString() => 'SavePlaceParams(${kind.name}, redacted)';
}
