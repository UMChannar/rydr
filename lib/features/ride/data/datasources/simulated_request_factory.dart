import 'dart:math';

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// Makes up rider requests around a point so the driver app has something to
/// accept in the demo. Pure data: it never touches storage or the UI.
class SimulatedRequestFactory {
  SimulatedRequestFactory({
    required this._random,
    required this._fareCalculator,
  });

  static const double minPickupMeters = 400;
  static const double maxPickupMeters = 2500;
  static const double minTripMeters = 2500;
  static const double maxTripMeters = 8000;

  /// Road distance relative to the straight line between the two ends.
  static const double _roadFactor = 1.3;

  /// Average city speed used for the duration: 30 km/h in metres per second.
  static const double _metersPerSecond = 30000 / 3600;

  static const _placeNames = <(String, String)>[
    ('Centaurus Mall', 'Jinnah Avenue'),
    ('Faisal Mosque', 'Shah Faisal Avenue'),
    ('Pakistan Monument', 'Shakarparian'),
    ('Serena Hotel', 'Khayaban-e-Suhrawardy'),
    ('F-7 Markaz', 'Jinnah Super Market'),
    ('Safa Gold Mall', 'F-7 Markaz'),
    ('Giga Mall', 'DHA Phase 2'),
    ('Islamabad Club', 'Club Road'),
  ];

  final Random _random;
  final FareCalculator _fareCalculator;
  var _riders = 0;

  /// A `requested` cash ride of [rideType] picking up near [near]; the rider
  /// is [riderId], or the next made-up rider. A [dropoffPlace] index fixes the
  /// drop-off name (wrapping around the seed names); the pickup name is then
  /// drawn from the others.
  RideModel build({
    required String id,
    required Coordinates near,
    required RideType rideType,
    required DateTime requestedAt,
    String? riderId,
    int? dropoffPlace,
  }) {
    final pickupAt = GeoMath.offset(
      near,
      _between(minPickupMeters, maxPickupMeters),
      _random.nextDouble() * 360,
    );
    final dropoffAt = GeoMath.offset(
      pickupAt,
      _between(minTripMeters, maxTripMeters),
      _random.nextDouble() * 360,
    );
    final distanceMeters =
        (GeoMath.distanceMeters(pickupAt, dropoffAt) * _roadFactor).round();
    final durationSeconds = (distanceMeters / _metersPerSecond).round();
    final int pickupName;
    final int dropoffName;
    if (dropoffPlace == null) {
      pickupName = _random.nextInt(_placeNames.length);
      // Skip the pickup's entry so both ends never share a name.
      dropoffName =
          (pickupName + 1 + _random.nextInt(_placeNames.length - 1)) %
          _placeNames.length;
    } else {
      dropoffName = dropoffPlace % _placeNames.length;
      pickupName =
          (dropoffName + 1 + _random.nextInt(_placeNames.length - 1)) %
          _placeNames.length;
    }
    return RideModel(
      id: id,
      riderId: riderId ?? 'sim-rider-${++_riders}',
      status: RideStatus.requested,
      pickup: _place(pickupAt, pickupName),
      dropoff: _place(dropoffAt, dropoffName),
      rideType: rideType,
      route: TripRoute(
        distanceMeters: distanceMeters,
        durationSeconds: durationSeconds,
        points: [pickupAt, dropoffAt],
      ),
      fare: _fareCalculator.calculate(
        distanceMeters: distanceMeters,
        durationSeconds: durationSeconds,
        rate: FareConfig.defaults.rateFor(rideType),
      ),
      paymentMethod: const CashPayment(),
      requestedAtMs: requestedAt.toUtc().millisecondsSinceEpoch,
    );
  }

  double _between(double min, double max) =>
      min + _random.nextDouble() * (max - min);

  Place _place(Coordinates at, int nameIndex) {
    final (name, address) = _placeNames[nameIndex];
    return Place(
      id: Place.geoId(at),
      name: name,
      address: address,
      coordinates: at,
    );
  }
}
