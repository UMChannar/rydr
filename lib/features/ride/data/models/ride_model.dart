import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/polyline_decoder.dart';
import 'package:rydr/core/utils/polyline_encoder.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// A `rides/{id}` document. [toMap] is the document body (the id is the doc
/// id, not a field); money stays in paisa and [requestedAtMs] is UTC
/// milliseconds, which the Firebase swap turns into a server timestamp.
class RideModel extends Equatable {
  const RideModel({
    required this.id,
    required this.riderId,
    required this.status,
    this.cancelReason,
    this.driverId,
    required this.pickup,
    required this.dropoff,
    required this.rideType,
    required this.route,
    required this.fare,
    required this.paymentMethod,
    required this.requestedAtMs,
    this.arrivedAtMs,
    this.startedAtMs,
    this.completedAtMs,
    this.driverReview,
    this.tip = 0,
  });

  /// A new ride in the `requested` status.
  factory RideModel.fromRequest(
    RideRequest request, {
    required String id,
    required DateTime requestedAt,
  }) => RideModel(
    id: id,
    riderId: request.riderId,
    status: RideStatus.requested,
    pickup: request.pickup,
    dropoff: request.dropoff,
    rideType: request.rideType,
    route: request.route,
    fare: request.fare,
    paymentMethod: request.paymentMethod,
    requestedAtMs: requestedAt.toUtc().millisecondsSinceEpoch,
  );

  /// Throws a [ServerException] when the document is not a ride.
  factory RideModel.fromMap(String id, Map<String, Object?> map) {
    try {
      return RideModel(
        id: id,
        riderId: map['riderId']! as String,
        status: _statusFromStored(map['status']! as String),
        cancelReason: map['cancelReason'] == null
            ? null
            : _reasonFromStored(map['cancelReason']! as String),
        driverId: map['driverId'] as String?,
        pickup: _placeFromMap(map['pickup']! as Map<String, Object?>),
        dropoff: _placeFromMap(map['dropoff']! as Map<String, Object?>),
        rideType: RideType.values.byName(map['rideType']! as String),
        route: _routeFromMap(map['route']! as Map<String, Object?>),
        fare: _fareFromMap(map['fare']! as Map<String, Object?>),
        paymentMethod: _paymentFromMap(
          map['paymentMethod']! as Map<String, Object?>,
        ),
        requestedAtMs: map['requestedAt']! as int,
        arrivedAtMs: map['arrivedAt'] as int?,
        startedAtMs: map['startedAt'] as int?,
        completedAtMs: map['completedAt'] as int?,
        driverReview: map['driverReview'] == null
            ? null
            : DriverReviewModel.fromMap(
                map['driverReview']! as Map<String, Object?>,
              ),
        tip: _tipFromMap(map['tip']),
      );
    } on ServerException {
      rethrow;
    } on Object {
      // TypeError and ArgumentError messages can quote the document.
      throw const ServerException('Malformed ride document');
    }
  }

  static int _tipFromMap(Object? stored) {
    final tip = stored as int? ?? 0;
    if (tip < 0) throw const ServerException('Malformed ride document');
    return tip;
  }

  factory RideModel.fromEntity(Ride ride) => RideModel(
    id: ride.id,
    riderId: ride.riderId,
    status: ride.status,
    cancelReason: ride.cancelReason,
    driverId: ride.driverId,
    pickup: ride.pickup,
    dropoff: ride.dropoff,
    rideType: ride.rideType,
    route: ride.route,
    fare: ride.fare,
    paymentMethod: ride.paymentMethod,
    requestedAtMs: ride.requestedAt.toUtc().millisecondsSinceEpoch,
    arrivedAtMs: ride.arrivedAt?.toUtc().millisecondsSinceEpoch,
    startedAtMs: ride.startedAt?.toUtc().millisecondsSinceEpoch,
    completedAtMs: ride.completedAt?.toUtc().millisecondsSinceEpoch,
    driverReview: ride.driverReview == null
        ? null
        : DriverReviewModel.fromEntity(ride.driverReview!),
    tip: ride.tip,
  );

  final String id;
  final String riderId;
  final RideStatus status;
  final CancelReason? cancelReason;
  final String? driverId;
  final Place pickup;
  final Place dropoff;
  final RideType rideType;
  final TripRoute route;
  final FareBreakdown fare;
  final PaymentMethod paymentMethod;
  final int requestedAtMs;
  final int? arrivedAtMs;
  final int? startedAtMs;
  final int? completedAtMs;

  /// The rider's rating of the driver, once given.
  final DriverReviewModel? driverReview;

  /// Paisa.
  final int tip;

  Map<String, Object?> toMap() => {
    'riderId': riderId,
    'status': _statusToStored(status),
    if (cancelReason != null) 'cancelReason': _storedReasons[cancelReason]!,
    if (driverId != null) 'driverId': driverId,
    'pickup': _placeToMap(pickup),
    'dropoff': _placeToMap(dropoff),
    'rideType': rideType.name,
    'route': {
      'distanceMeters': route.distanceMeters,
      'durationSeconds': route.durationSeconds,
      // One string: Firestore rejects arrays nested in arrays.
      'points': PolylineEncoder.encode(route.points),
    },
    'fare': {
      'baseFare': fare.baseFare,
      'distanceCharge': fare.distanceCharge,
      'timeCharge': fare.timeCharge,
      'subtotal': fare.subtotal,
      'minimumApplied': fare.minimumApplied,
      'fare': fare.fare,
      'discount': fare.discount,
      'total': fare.total,
    },
    'paymentMethod': switch (paymentMethod) {
      CashPayment() => {'type': 'cash'},
      CardPayment(:final brand, :final last4) => {
        'type': 'card',
        'brand': brand,
        'last4': last4,
      },
    },
    'requestedAt': requestedAtMs,
    if (arrivedAtMs != null) 'arrivedAt': arrivedAtMs,
    if (startedAtMs != null) 'startedAt': startedAtMs,
    if (completedAtMs != null) 'completedAt': completedAtMs,
    if (driverReview != null) 'driverReview': driverReview!.toMap(),
    'tip': tip,
  };

  Ride toEntity() => Ride(
    id: id,
    riderId: riderId,
    status: status,
    cancelReason: cancelReason,
    driverId: driverId,
    pickup: pickup,
    dropoff: dropoff,
    rideType: rideType,
    route: route,
    fare: fare,
    paymentMethod: paymentMethod,
    requestedAt: DateTime.fromMillisecondsSinceEpoch(
      requestedAtMs,
      isUtc: true,
    ),
    arrivedAt: _dateOf(arrivedAtMs),
    startedAt: _dateOf(startedAtMs),
    completedAt: _dateOf(completedAtMs),
    driverReview: driverReview?.toEntity(),
    tip: tip,
  );

  static DateTime? _dateOf(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  @override
  List<Object?> get props => [
    id,
    riderId,
    status,
    cancelReason,
    driverId,
    pickup,
    dropoff,
    rideType,
    route,
    fare,
    paymentMethod,
    requestedAtMs,
    arrivedAtMs,
    startedAtMs,
    completedAtMs,
    driverReview,
    tip,
  ];

  @override
  String toString() => 'RideModel(${status.name})';

  static Map<String, Object?> _placeToMap(Place place) => {
    'id': place.id,
    'name': place.name,
    'address': place.address,
    'lat': place.coordinates.latitude,
    'lng': place.coordinates.longitude,
  };

  static Place _placeFromMap(Map<String, Object?> map) => Place(
    id: map['id']! as String,
    name: map['name']! as String,
    address: map['address']! as String,
    coordinates: Coordinates(
      (map['lat']! as num).toDouble(),
      (map['lng']! as num).toDouble(),
    ),
  );

  static TripRoute _routeFromMap(Map<String, Object?> map) => TripRoute(
    distanceMeters: map['distanceMeters']! as int,
    durationSeconds: map['durationSeconds']! as int,
    points: PolylineDecoder.decode(map['points']! as String),
  );

  // Explicit, so renaming an enum value can never change stored documents.
  static const _storedStatuses = {
    RideStatus.requested: 'requested',
    RideStatus.accepted: 'accepted',
    RideStatus.driverArriving: 'driver_arriving',
    RideStatus.driverArrived: 'driver_arrived',
    RideStatus.inProgress: 'in_progress',
    RideStatus.completed: 'completed',
    RideStatus.cancelledByRider: 'cancelled_by_rider',
    RideStatus.cancelledByDriver: 'cancelled_by_driver',
    RideStatus.noDriverFound: 'no_driver_found',
  };

  static const _storedReasons = {
    CancelReason.driverTooSlow: 'driver_too_slow',
    CancelReason.plansChanged: 'plans_changed',
    CancelReason.bookedByMistake: 'booked_by_mistake',
    CancelReason.wrongPickup: 'wrong_pickup',
    CancelReason.other: 'other',
  };

  static CancelReason _reasonFromStored(String stored) {
    for (final MapEntry(:key, :value) in _storedReasons.entries) {
      if (value == stored) return key;
    }
    throw const ServerException('Unknown cancellation reason');
  }

  /// Returns the document with its status and cancellation reason replaced.
  /// The driver stays unless [driverId] is given. [atMs] stamps the moment
  /// of the change on the field that matches [status] (arrived, started or
  /// completed); other fields keep their value.
  RideModel withStatus(
    RideStatus status, {
    CancelReason? cancelReason,
    String? driverId,
    int? atMs,
  }) => RideModel(
    id: id,
    riderId: riderId,
    status: status,
    cancelReason: cancelReason,
    driverId: driverId ?? this.driverId,
    pickup: pickup,
    dropoff: dropoff,
    rideType: rideType,
    route: route,
    fare: fare,
    paymentMethod: paymentMethod,
    requestedAtMs: requestedAtMs,
    arrivedAtMs: status == RideStatus.driverArrived
        ? atMs ?? arrivedAtMs
        : arrivedAtMs,
    startedAtMs: status == RideStatus.inProgress
        ? atMs ?? startedAtMs
        : startedAtMs,
    completedAtMs: status == RideStatus.completed
        ? atMs ?? completedAtMs
        : completedAtMs,
    driverReview: driverReview,
    tip: tip,
  );

  /// Returns the document with the rider's [review] and [tip] added; every
  /// other field keeps its value.
  RideModel withReview(DriverReviewModel review, {required int tip}) =>
      RideModel(
        id: id,
        riderId: riderId,
        status: status,
        cancelReason: cancelReason,
        driverId: driverId,
        pickup: pickup,
        dropoff: dropoff,
        rideType: rideType,
        route: route,
        fare: fare,
        paymentMethod: paymentMethod,
        requestedAtMs: requestedAtMs,
        arrivedAtMs: arrivedAtMs,
        startedAtMs: startedAtMs,
        completedAtMs: completedAtMs,
        driverReview: review,
        tip: tip,
      );

  /// Reads only the status of a stored document; null when it is absent or
  /// not a known status.
  static RideStatus? statusOfMap(Map<String, Object?> map) {
    final stored = map['status'];
    if (stored is! String) return null;
    for (final MapEntry(:key, :value) in _storedStatuses.entries) {
      if (value == stored) return key;
    }
    return null;
  }

  static String _statusToStored(RideStatus status) => _storedStatuses[status]!;

  static RideStatus _statusFromStored(String stored) {
    for (final MapEntry(:key, :value) in _storedStatuses.entries) {
      if (value == stored) return key;
    }
    throw const ServerException('Unknown ride status');
  }

  static FareBreakdown _fareFromMap(Map<String, Object?> map) => FareBreakdown(
    baseFare: map['baseFare']! as int,
    distanceCharge: map['distanceCharge']! as int,
    timeCharge: map['timeCharge']! as int,
    subtotal: map['subtotal']! as int,
    minimumApplied: map['minimumApplied']! as bool,
    fare: map['fare']! as int,
    discount: map['discount']! as int,
    total: map['total']! as int,
  );

  static PaymentMethod _paymentFromMap(Map<String, Object?> map) =>
      switch (map['type']) {
        'cash' => const CashPayment(),
        'card' => CardPayment(
          brand: map['brand']! as String,
          last4: map['last4']! as String,
        ),
        _ => throw const ServerException('Unknown payment method'),
      };
}
