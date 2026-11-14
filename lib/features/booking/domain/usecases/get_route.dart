import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';

/// The driving route between two points, without pricing it. The result is
/// null when no road connects them.
class GetRoute implements UseCase<TripRoute?, RouteParams> {
  const GetRoute(this._routes);

  final RouteRepository _routes;

  @override
  Future<Result<TripRoute?>> call(RouteParams params) =>
      _routes.getRoute(params.from, params.to);
}
