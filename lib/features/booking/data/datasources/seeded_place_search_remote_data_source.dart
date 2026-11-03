import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seed_places_loader.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

/// Demo-mode search over the bundled Islamabad places.
class SeededPlaceSearchRemoteDataSource implements PlaceSearchRemoteDataSource {
  const SeededPlaceSearchRemoteDataSource(
    this._seeds, {
    this.latency = const Duration(milliseconds: 250),
  });

  final SeedPlacesLoader _seeds;
  final Duration latency;

  @override
  Future<List<PlaceModel>> search(
    String query, {
    required Coordinates near,
    int limit = 8,
  }) async {
    await Future<void>.delayed(latency);
    final tokens = query.toLowerCase().split(' ').where((t) => t.isNotEmpty);
    final matches = [
      for (final place in await _seeds.load())
        if (tokens.every(
          (token) =>
              '${place.name} ${place.address}'.toLowerCase().contains(token),
        ))
          place,
    ];
    double distance(PlaceModel place) => GeoMath.distanceMeters(
      near,
      Coordinates(place.latitude, place.longitude),
    );
    matches.sort((a, b) => distance(a).compareTo(distance(b)));
    return matches.take(limit).toList();
  }
}
