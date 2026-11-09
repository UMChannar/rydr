import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

const centaurus = Place(
  id: 'seed:centaurus-mall',
  name: 'Centaurus Mall',
  address: 'Jinnah Avenue, F-8/4',
  coordinates: Coordinates(33.7081, 73.0507),
);

const faisalMosque = Place(
  id: 'seed:faisal-mosque',
  name: 'Faisal Mosque',
  address: 'Shah Faisal Avenue, E-7',
  coordinates: Coordinates(33.7295, 73.0372),
);

const blueArea = Coordinates(33.6938, 73.0652);
const centaurusCoordinates = Coordinates(33.7081, 73.0507);
const faisalMosqueCoordinates = Coordinates(33.7295, 73.0372);

class MockRideOptionsBloc extends MockBloc<RideOptionsEvent, RideOptionsState>
    implements RideOptionsBloc {}

class MockCheckoutBloc extends MockBloc<CheckoutEvent, CheckoutState>
    implements CheckoutBloc {}

/// A checkout with nothing submitted, for screens that only show the button.
MockCheckoutBloc idleCheckout() {
  final checkout = MockCheckoutBloc();
  when(() => checkout.state).thenReturn(const CheckoutState());
  return checkout;
}

FareBreakdown _fare(int rupees) => FareBreakdown(
  baseFare: 0,
  distanceCharge: 0,
  timeCharge: 0,
  subtotal: rupees * 100,
  minimumApplied: false,
  fare: rupees * 100,
  discount: 0,
  total: rupees * 100,
);

/// 6.4 km in 18 min: Bike Rs 240 (no driver), Economy Rs 520 in 4 min and
/// Comfort Rs 1,250 in 6 min, quoted at 14:00 UTC.
final sampleQuote = RideQuote(
  route: const TripRoute(
    distanceMeters: 6400,
    durationSeconds: 1080,
    points: [blueArea, Coordinates(33.7, 73.1), Coordinates(33.73, 73.1)],
  ),
  options: [
    RideOption(type: RideType.bike, fare: _fare(240), pickupEta: null),
    RideOption(
      type: RideType.economy,
      fare: _fare(520),
      pickupEta: const Duration(minutes: 4),
    ),
    RideOption(
      type: RideType.comfort,
      fare: _fare(1250),
      pickupEta: const Duration(minutes: 6),
    ),
  ],
  quotedAt: DateTime.utc(2026, 11, 8, 14),
);
