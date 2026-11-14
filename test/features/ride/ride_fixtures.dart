import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../booking/booking_fixtures.dart';

/// Economy from Centaurus Mall to Faisal Mosque at Rs 520, paid in cash.
const sampleRiderId = 'uid-1';

final sampleRequest = RideRequest(
  riderId: sampleRiderId,
  pickup: centaurus,
  dropoff: faisalMosque,
  rideType: RideType.economy,
  route: sampleQuote.route,
  fare: sampleQuote.optionFor(RideType.economy).fare,
  paymentMethod: const CashPayment(),
);

const sampleRideId = '6f1c2a8e-3b7d-4e2a-9c51-0d8f7a1b2c3d';

/// [sampleRequest] as a ride, requested at 14:00 UTC.
final sampleRide = Ride(
  id: sampleRideId,
  riderId: sampleRiderId,
  status: RideStatus.requested,
  pickup: sampleRequest.pickup,
  dropoff: sampleRequest.dropoff,
  rideType: sampleRequest.rideType,
  route: sampleRequest.route,
  fare: sampleRequest.fare,
  paymentMethod: sampleRequest.paymentMethod,
  requestedAt: DateTime.utc(2026, 11, 8, 14),
);

class MockGetRoute extends Mock implements GetRoute {}

/// A [GetRoute] that finds no route for any pair of points.
MockGetRoute getRouteFindingNone() {
  registerFallbackValue(
    const RouteParams(from: Coordinates(0, 0), to: Coordinates(0, 0)),
  );
  final getRoute = MockGetRoute();
  when(() => getRoute(any()))
      .thenAnswer((_) async => const Ok<TripRoute?>(null));
  return getRoute;
}
