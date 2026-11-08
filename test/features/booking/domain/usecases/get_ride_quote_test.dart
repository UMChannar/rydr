import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/repositories/fare_config_repository.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/booking/domain/usecases/get_ride_quote.dart';
import 'package:rydr/features/booking/domain/usecases/ride_quote_params.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/repositories/nearby_drivers_repository.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';

import '../../../../helpers/fake_clock.dart';

class _MockRoutes extends Mock implements RouteRepository {}

class _MockFareConfig extends Mock implements FareConfigRepository {}

class _MockNearby extends Mock implements NearbyDriversRepository {}

void main() {
  const pickup = Coordinates(33.7, 73.05);
  const dropoff = Coordinates(33.75, 73.1);
  const params = RideQuoteParams(pickup: pickup, dropoff: dropoff);
  const route = TripRoute(
    distanceMeters: 6400,
    durationSeconds: 1080,
    points: [pickup, dropoff],
  );
  const driver = NearbyDriver(
    id: 'd1',
    position: Coordinates(33.705, 73.05),
    bearing: 0,
    rideType: RideType.economy,
  );

  late _MockRoutes routes;
  late _MockFareConfig fareConfig;
  late _MockNearby nearby;
  late FakeClock clock;

  GetRideQuote build() => GetRideQuote(
    routes: routes,
    fareConfig: fareConfig,
    nearbyDrivers: WatchNearbyDrivers(nearby),
    calculator: const FareCalculator(),
    etaEstimator: const PickupEtaEstimator(),
    clock: clock,
    driversTimeout: const Duration(milliseconds: 20),
  );

  setUpAll(() {
    registerFallbackValue(pickup);
  });

  setUp(() {
    routes = _MockRoutes();
    fareConfig = _MockFareConfig();
    nearby = _MockNearby();
    clock = FakeClock();
    when(() => routes.getRoute(any(), any())).thenAnswer(
      (_) async => const Ok(route),
    );
    when(() => fareConfig.getFareConfig()).thenAnswer(
      (_) async => Ok(FareConfig.defaults),
    );
    when(() => nearby.watchNearbyDrivers(any())).thenAnswer(
      (_) => Stream.value(const Ok([driver])),
    );
  });

  test('a trip under 100 m is not quoted and costs no requests', () async {
    final result = await build()(
      const RideQuoteParams(
        pickup: pickup,
        dropoff: Coordinates(33.7005, 73.05),
      ),
    );

    expect((result as Ok<RideQuote?>).value, isNull);
    verifyZeroInteractions(routes);
    verifyZeroInteractions(nearby);
  });

  test('a route failure is passed on', () async {
    when(() => routes.getRoute(any(), any())).thenAnswer(
      (_) async => const Err(NetworkFailure()),
    );

    final result = await build()(params);

    expect(result, isA<Err<RideQuote?>>());
    expect((result as Err<RideQuote?>).failure, const NetworkFailure());
  });

  test('no route is a null quote', () async {
    when(() => routes.getRoute(any(), any())).thenAnswer(
      (_) async => const Ok(null),
    );

    final result = await build()(params);

    expect((result as Ok<RideQuote?>).value, isNull);
  });

  test('quotes the three ride types in order with fares and ETAs', () async {
    final result = await build()(params);

    final quote = (result as Ok<RideQuote?>).value!;
    expect(quote.route, route);
    expect(quote.quotedAt, clock.now());
    expect([for (final o in quote.options) o.type], RideType.values);
    expect(
      [for (final o in quote.options) o.fare.total],
      [24000, 52000, 78000],
    );
    expect(quote.optionFor(RideType.economy).pickupEta, isNotNull);
    expect(quote.optionFor(RideType.bike).pickupEta, isNull);
    expect(quote.optionFor(RideType.comfort).pickupEta, isNull);
  });

  test('arrival is the quote time plus pickup ETA plus the route', () async {
    final quote = ((await build()(params)) as Ok<RideQuote?>).value!;
    final economy = quote.optionFor(RideType.economy);

    expect(
      quote.arrivalFor(economy),
      clock.now().add(economy.pickupEta!).add(route.duration),
    );
    expect(quote.arrivalFor(quote.optionFor(RideType.bike)), isNull);
  });

  test('a drivers error leaves out the ETAs but still quotes', () async {
    when(() => nearby.watchNearbyDrivers(any())).thenAnswer(
      (_) => Stream.value(const Err(NetworkFailure())),
    );

    final quote = ((await build()(params)) as Ok<RideQuote?>).value!;

    expect(quote.options.map((o) => o.pickupEta), everyElement(isNull));
    expect(quote.options, hasLength(3));
  });

  test('a drivers stream that never answers times out to no ETAs', () async {
    final controller = StreamController<Result<List<NearbyDriver>>>();
    addTearDown(controller.close);
    when(() => nearby.watchNearbyDrivers(any())).thenAnswer(
      (_) => controller.stream,
    );

    final quote = ((await build()(params)) as Ok<RideQuote?>).value!;

    expect(quote.options.map((o) => o.pickupEta), everyElement(isNull));
    await pumpEventQueue();
    expect(controller.hasListener, isFalse);
  });

  test('a fare config failure falls back to the default rates', () async {
    when(() => fareConfig.getFareConfig()).thenAnswer(
      (_) async => const Err(CacheFailure()),
    );

    final quote = ((await build()(params)) as Ok<RideQuote?>).value!;

    expect(
      [for (final o in quote.options) o.fare.total],
      [24000, 52000, 78000],
    );
  });

  test('custom rates change the fares', () async {
    final defaults = FareConfig.defaults;
    when(() => fareConfig.getFareConfig()).thenAnswer(
      (_) async => Ok(
        FareConfig({
          ...defaults.rates,
          RideType.bike: defaults.rateFor(RideType.comfort),
        }),
      ),
    );

    final quote = ((await build()(params)) as Ok<RideQuote?>).value!;

    expect(quote.optionFor(RideType.bike).fare.total, 78000);
  });
}
