import 'dart:async';

import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/repositories/fare_config_repository.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/booking/domain/usecases/ride_quote_params.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';

/// Prices a trip for every ride type. The result is null when there is
/// nothing to quote: the two points are too close, or no road connects them.
class GetRideQuote implements UseCase<RideQuote?, RideQuoteParams> {
  const GetRideQuote({
    required this._routes,
    required this._fareConfig,
    required this._nearbyDrivers,
    required this._calculator,
    required this._etaEstimator,
    required this._clock,
    this.driversTimeout = const Duration(seconds: 3),
  });

  /// Trips shorter than this (straight line) are not quoted.
  static const double minTripMeters = 100;

  final Duration driversTimeout;
  final RouteRepository _routes;
  final FareConfigRepository _fareConfig;
  final WatchNearbyDrivers _nearbyDrivers;
  final FareCalculator _calculator;
  final PickupEtaEstimator _etaEstimator;
  final Clock _clock;

  @override
  Future<Result<RideQuote?>> call(RideQuoteParams params) async {
    final pickup = params.pickup;
    if (GeoMath.distanceMeters(pickup, params.dropoff) < minTripMeters) {
      return const Ok(null);
    }
    final routeFuture = _routes.getRoute(pickup, params.dropoff);
    final configFuture = _fareConfig.getFareConfig();
    final driversFuture = _loadDrivers(pickup);

    final routeResult = await routeFuture;
    if (routeResult is Err<TripRoute?>) return Err(routeResult.failure);
    final route = (routeResult as Ok<TripRoute?>).value;
    if (route == null) return const Ok(null);

    final config = switch (await configFuture) {
      Ok(:final value) => value,
      Err() => FareConfig.defaults,
    };
    final drivers = await driversFuture;
    return Ok(
      RideQuote(
        route: route,
        quotedAt: _clock.now(),
        options: [
          for (final type in RideType.values)
            RideOption(
              type: type,
              fare: _calculator.calculate(
                distanceMeters: route.distanceMeters,
                durationSeconds: route.durationSeconds,
                rate: config.rateFor(type),
              ),
              pickupEta: _etaEstimator.estimate(
                pickup: pickup,
                type: type,
                drivers: drivers,
              ),
            ),
        ],
      ),
    );
  }

  /// Returns the nearby drivers once, or none when they cannot be loaded in
  /// time: ETAs are a nicety and must never block or fail a quote.
  Future<List<NearbyDriver>> _loadDrivers(Coordinates pickup) async {
    try {
      final result = await _nearbyDrivers(pickup).timeout(driversTimeout).first;
      return switch (result) {
        Ok(:final value) => value,
        Err() => const [],
      };
    } on Object {
      return const [];
    }
  }
}
