import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

/// A place the rider pinned to a slot ([SavedPlaceKind.home] or work).
final class SavedPlace extends Equatable {
  const SavedPlace({required this.id, required this.kind, required this.place});

  final String id;
  final SavedPlaceKind kind;
  final Place place;

  @override
  List<Object?> get props => [id, kind, place];

  @override
  String toString() => 'SavedPlace(${kind.name}, redacted)';
}
