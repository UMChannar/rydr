import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

/// Photon autocomplete (OpenStreetMap data), limited to Pakistan.
class PhotonPlaceSearchRemoteDataSource implements PlaceSearchRemoteDataSource {
  const PhotonPlaceSearchRemoteDataSource(
    this._client, {
    required this.baseUrl,
  });

  /// minLon,minLat,maxLon,maxLat
  static const bbox = '60.87,23.69,77.84,37.08';

  final JsonHttpClient _client;
  final String baseUrl;

  @override
  Future<List<PlaceModel>> search(
    String query, {
    required Coordinates near,
    int limit = 8,
  }) async {
    final uri = Uri.parse(baseUrl).replace(
      path: '/api/',
      queryParameters: {
        'q': query,
        'lat': near.latitude.toStringAsFixed(4),
        'lon': near.longitude.toStringAsFixed(4),
        'limit': '$limit',
        'lang': 'en',
        'bbox': bbox,
      },
    );
    final json = await _client.getJson(uri);
    final features = json is Map<String, Object?> ? json['features'] : null;
    if (features is! List) throw const ServerException('Unexpected response');
    return [
      for (final feature in features) ?PlaceModel.fromPhotonFeature(feature),
    ];
  }
}
