import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

/// Nominatim reverse geocoding under its usage policy: requests run one at a
/// time, start at least a second apart, and answers are cached.
class NominatimReverseGeocodingRemoteDataSource
    implements ReverseGeocodingRemoteDataSource {
  NominatimReverseGeocodingRemoteDataSource(
    this._client, {
    required this.baseUrl,
    required this._clock,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const minGap = Duration(seconds: 1);
  static const cacheSize = 50;

  final JsonHttpClient _client;
  final String baseUrl;
  final Clock _clock;
  final Future<void> Function(Duration) _wait;

  final _cache = <String, Map<String, Object?>>{};
  Future<void> _tail = Future<void>.value();
  DateTime? _lastStart;

  @override
  Future<PlaceModel> reverse(Coordinates coordinates) {
    final key = _key(coordinates);
    final cached = _cached(key);
    if (cached != null) {
      return Future.value(
        PlaceModel.fromNominatimJson(cached, at: coordinates),
      );
    }
    final result = _tail.then((_) => _fetch(coordinates, key));
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<PlaceModel> _fetch(Coordinates coordinates, String key) async {
    final cached = _cached(key);
    if (cached != null) {
      return PlaceModel.fromNominatimJson(cached, at: coordinates);
    }
    final last = _lastStart;
    if (last != null) {
      final remaining = minGap - _clock.now().difference(last);
      if (remaining > Duration.zero) await _wait(remaining);
    }
    _lastStart = _clock.now();

    final uri = Uri.parse(baseUrl).replace(
      path: '/reverse',
      queryParameters: {
        'lat': coordinates.latitude.toStringAsFixed(6),
        'lon': coordinates.longitude.toStringAsFixed(6),
        'format': 'jsonv2',
        'zoom': '18',
        'addressdetails': '1',
        'accept-language': 'en',
      },
    );
    final json = await _client.getJson(uri);
    if (json is! Map<String, Object?> || json.containsKey('error')) {
      throw const ServerException('No address found');
    }
    final place = PlaceModel.fromNominatimJson(json, at: coordinates);
    _cache[key] = json;
    if (_cache.length > cacheSize) _cache.remove(_cache.keys.first);
    return place;
  }

  /// A hit moves the entry to the most recent end, so eviction drops the
  /// least recently used point.
  Map<String, Object?>? _cached(String key) {
    final json = _cache.remove(key);
    if (json != null) _cache[key] = json;
    return json;
  }

  static String _key(Coordinates c) =>
      '${c.latitude.toStringAsFixed(4)},${c.longitude.toStringAsFixed(4)}';
}
