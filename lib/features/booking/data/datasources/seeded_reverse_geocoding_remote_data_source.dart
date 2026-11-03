import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seed_places_loader.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

/// Demo-mode reverse geocoding: names the pin after the nearest seeded place.
class SeededReverseGeocodingRemoteDataSource
    implements ReverseGeocodingRemoteDataSource {
  const SeededReverseGeocodingRemoteDataSource(
    this._seeds, {
    this.latency = const Duration(milliseconds: 250),
  });

  final SeedPlacesLoader _seeds;
  final Duration latency;

  @override
  Future<PlaceModel> reverse(Coordinates coordinates) async {
    await Future<void>.delayed(latency);
    final seeds = await _seeds.load();
    if (seeds.isEmpty) throw const CacheException('No seeded places');
    double distance(PlaceModel place) => GeoMath.distanceMeters(
      coordinates,
      Coordinates(place.latitude, place.longitude),
    );
    final nearest = seeds.reduce(
      (best, next) => distance(next) < distance(best) ? next : best,
    );
    return PlaceModel(
      id: Place.geoId(coordinates),
      name: nearest.name,
      address: nearest.address,
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
    );
  }
}
