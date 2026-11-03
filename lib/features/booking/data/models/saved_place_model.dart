import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

class SavedPlaceModel extends Equatable {
  const SavedPlaceModel({
    required this.id,
    required this.kind,
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory SavedPlaceModel.fromRow(Map<String, Object?> row) => SavedPlaceModel(
    id: row['id']! as String,
    kind: SavedPlaceKind.values.byName(row['kind']! as String),
    placeId: row['place_id']! as String,
    name: row['name']! as String,
    address: row['address']! as String,
    latitude: (row['latitude']! as num).toDouble(),
    longitude: (row['longitude']! as num).toDouble(),
  );

  final String id;
  final SavedPlaceKind kind;
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  SavedPlace toEntity() => SavedPlace(
    id: id,
    kind: kind,
    place: Place(
      id: placeId,
      name: name,
      address: address,
      coordinates: Coordinates(latitude, longitude),
    ),
  );

  @override
  List<Object?> get props => [
    id,
    kind,
    placeId,
    name,
    address,
    latitude,
    longitude,
  ];

  @override
  String toString() => 'SavedPlaceModel(${kind.name}, redacted)';
}
