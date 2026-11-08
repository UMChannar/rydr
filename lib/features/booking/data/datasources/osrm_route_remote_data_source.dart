import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/trip_route_model.dart';

/// OSRM driving routes. The public demo server allows about one request a
/// second, so requests run one at a time and start at least a second apart.
class OsrmRouteRemoteDataSource implements RouteRemoteDataSource {
  OsrmRouteRemoteDataSource(
    this._client, {
    required this.baseUrl,
    required this._clock,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const minGap = Duration(seconds: 1);

  final JsonHttpClient _client;
  final String baseUrl;
  final Clock _clock;
  final Future<void> Function(Duration) _wait;

  Future<void> _tail = Future<void>.value();
  DateTime? _lastStart;

  /// Requests are queued: one at a time, each starting at least a second
  /// after the previous one (OSRM demo server policy). A slow request delays
  /// the ones behind it, and superseded requests are not cancelled.
  @override
  Future<TripRouteModel?> route(Coordinates from, Coordinates to) {
    final result = _tail.then((_) => _fetch(from, to));
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<TripRouteModel?> _fetch(Coordinates from, Coordinates to) async {
    final last = _lastStart;
    if (last != null) {
      final remaining = minGap - _clock.now().difference(last);
      if (remaining > Duration.zero) await _wait(remaining);
    }
    _lastStart = _clock.now();

    final uri = Uri.parse(baseUrl).replace(
      path: '/route/v1/driving/${_lngLat(from)};${_lngLat(to)}',
      queryParameters: {'overview': 'full', 'geometries': 'polyline6'},
    );
    final json = await _client.getJson(uri);
    if (json is! Map<String, Object?>) {
      throw const ServerException('Unexpected route response');
    }
    if (json['code'] != 'Ok') return null;
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) return null;
    final first = routes.first;
    if (first is! Map<String, Object?>) {
      throw const ServerException('Unexpected route response');
    }
    return TripRouteModel.fromOsrmJson(first);
  }

  static String _lngLat(Coordinates c) =>
      '${c.longitude.toStringAsFixed(6)},${c.latitude.toStringAsFixed(6)}';
}
