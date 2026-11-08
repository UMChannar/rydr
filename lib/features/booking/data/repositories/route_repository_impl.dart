import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';

class RouteRepositoryImpl implements RouteRepository {
  const RouteRepositoryImpl({required this._remote, required this._logger});

  final RouteRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Future<Result<TripRoute?>> getRoute(Coordinates from, Coordinates to) =>
      guard(
        () async => (await _remote.route(from, to))?.toEntity(),
        logger: _logger,
      );
}
