import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

class PlaceModel extends Equatable {
  const PlaceModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  /// One Photon GeoJSON feature, or null when it has neither a name nor a
  /// street (nothing a rider could recognise).
  static PlaceModel? fromPhotonFeature(Object? feature) {
    if (feature is! Map<String, Object?>) return null;
    final properties = feature['properties'];
    final geometry = feature['geometry'];
    if (properties is! Map<String, Object?> ||
        geometry is! Map<String, Object?>) {
      return null;
    }
    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) return null;
    final lon = coordinates[0];
    final lat = coordinates[1];
    if (lon is! num || lat is! num || !_inRange(lat, lon)) return null;

    final houseNumber = _text(properties['housenumber']);
    final street = _text(properties['street']);
    final streetLine = [
      houseNumber,
      street,
    ].where((part) => part.isNotEmpty).join(' ');
    final rawName = _text(properties['name']);
    final name = rawName.isNotEmpty
        ? rawName
        : (street.isEmpty ? '' : streetLine);
    if (name.isEmpty) return null;

    final address = _joinDistinct([
      streetLine,
      _text(properties['district']).isNotEmpty
          ? _text(properties['district'])
          : _text(properties['locality']),
      _text(properties['city']),
    ], except: name);

    final osmType = _text(properties['osm_type']);
    final osmId = properties['osm_id'];
    final id = osmType.isNotEmpty && osmId != null
        ? 'osm:$osmType$osmId'
        : geoId(Coordinates(lat.toDouble(), lon.toDouble()));
    return PlaceModel(
      id: id,
      name: name,
      address: address,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
    );
  }

  /// A Nominatim `jsonv2` reverse result. The pin stays at [at], the point the
  /// rider asked about, not the centre of the building Nominatim matched.
  static PlaceModel fromNominatimJson(
    Map<String, Object?> json, {
    required Coordinates at,
  }) {
    final rawAddress = json['address'];
    final parts = rawAddress is Map<String, Object?>
        ? rawAddress
        : const <String, Object?>{};
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = _text(parts[key]);
        if (value.isNotEmpty) return value;
      }
      return '';
    }

    final road = [
      _text(parts['house_number']),
      pick(['road', 'pedestrian', 'footway']),
    ].where((part) => part.isNotEmpty).join(' ');
    final area = pick(['suburb', 'neighbourhood', 'quarter', 'hamlet']);
    final city = pick(['city', 'town', 'village', 'county']);
    final displayFirst = _text(json['display_name']).split(',').first.trim();

    final name = [
      _text(json['name']),
      road,
      area,
      displayFirst,
    ].firstWhere((candidate) => candidate.isNotEmpty, orElse: () => '');
    if (name.isEmpty) throw const ServerException('Empty address');
    return PlaceModel(
      id: geoId(at),
      name: name,
      address: _joinDistinct([road, area, city], except: name),
      latitude: at.latitude,
      longitude: at.longitude,
    );
  }

  factory PlaceModel.fromSeedJson(Map<String, Object?> json) => PlaceModel(
    id: json['id']! as String,
    name: json['name']! as String,
    address: json['address']! as String,
    latitude: (json['lat']! as num).toDouble(),
    longitude: (json['lon']! as num).toDouble(),
  );

  factory PlaceModel.fromRecentRow(Map<String, Object?> row) => PlaceModel(
    id: row['id']! as String,
    name: row['name']! as String,
    address: row['address']! as String,
    latitude: (row['latitude']! as num).toDouble(),
    longitude: (row['longitude']! as num).toDouble(),
  );

  factory PlaceModel.fromEntity(Place place) => PlaceModel(
    id: place.id,
    name: place.name,
    address: place.address,
    latitude: place.coordinates.latitude,
    longitude: place.coordinates.longitude,
  );

  /// Id of a place known only by where it is.
  static String geoId(Coordinates at) =>
      'geo:${at.latitude.toStringAsFixed(5)},${at.longitude.toStringAsFixed(5)}';

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  Map<String, Object?> toRecentRow(int lastUsedAt) => {
    'id': id,
    'name': name,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'last_used_at': lastUsedAt,
  };

  Place toEntity() => Place(
    id: id,
    name: name,
    address: address,
    coordinates: Coordinates(latitude, longitude),
  );

  @override
  List<Object?> get props => [id, name, address, latitude, longitude];

  @override
  String toString() => 'PlaceModel(redacted)';

  static bool _inRange(num lat, num lon) =>
      lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;

  static String _text(Object? value) => value is String ? value.trim() : '';

  static String _joinDistinct(List<String> parts, {required String except}) {
    final seen = <String>{except.toLowerCase()};
    final kept = <String>[];
    for (final part in parts) {
      if (part.isNotEmpty && seen.add(part.toLowerCase())) kept.add(part);
    }
    return kept.join(', ');
  }
}
