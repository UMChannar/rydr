import 'dart:convert';

import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';

/// Converts a [RideModel] to and from a `rides_cache` row. The nested parts
/// of the document (places, route, payment, review) are JSON text; money is
/// integer paisa and timestamps are UTC milliseconds.
abstract final class RideCacheRow {
  static Map<String, Object?> fromModel(
    RideModel model, {
    required int cachedAtMs,
  }) {
    final doc = model.toMap();
    final fare = doc['fare']! as Map<String, Object?>;
    final review = doc['driverReview'];
    return {
      'id': model.id,
      'rider_id': model.riderId,
      'driver_id': model.driverId,
      'status': doc['status'],
      'cancel_reason': doc['cancelReason'],
      'ride_type': doc['rideType'],
      'pickup': jsonEncode(doc['pickup']),
      'dropoff': jsonEncode(doc['dropoff']),
      'route': jsonEncode(doc['route']),
      'base_fare': fare['baseFare'],
      'distance_charge': fare['distanceCharge'],
      'time_charge': fare['timeCharge'],
      'subtotal': fare['subtotal'],
      'minimum_applied': (fare['minimumApplied']! as bool) ? 1 : 0,
      'fare': fare['fare'],
      'discount': fare['discount'],
      'fare_total': fare['total'],
      'tip': model.tip,
      'payment_method': jsonEncode(doc['paymentMethod']),
      'driver_review': review == null ? null : jsonEncode(review),
      'requested_at': model.requestedAtMs,
      'arrived_at': model.arrivedAtMs,
      'started_at': model.startedAtMs,
      'completed_at': model.completedAtMs,
      'cached_at': cachedAtMs,
    };
  }

  /// Throws a [CacheException] when the row does not hold a ride.
  static RideModel toModel(Map<String, Object?> row) {
    try {
      final review = row['driver_review'] as String?;
      final doc = <String, Object?>{
        'riderId': row['rider_id'],
        'status': row['status'],
        'cancelReason': row['cancel_reason'],
        'driverId': row['driver_id'],
        'pickup': jsonDecode(row['pickup']! as String),
        'dropoff': jsonDecode(row['dropoff']! as String),
        'rideType': row['ride_type'],
        'route': jsonDecode(row['route']! as String),
        'fare': {
          'baseFare': row['base_fare'],
          'distanceCharge': row['distance_charge'],
          'timeCharge': row['time_charge'],
          'subtotal': row['subtotal'],
          'minimumApplied': row['minimum_applied'] == 1,
          'fare': row['fare'],
          'discount': row['discount'],
          'total': row['fare_total'],
        },
        'paymentMethod': jsonDecode(row['payment_method']! as String),
        'requestedAt': row['requested_at'],
        'arrivedAt': row['arrived_at'],
        'startedAt': row['started_at'],
        'completedAt': row['completed_at'],
        'driverReview': review == null ? null : jsonDecode(review),
        'tip': row['tip'],
      };
      return RideModel.fromMap(row['id']! as String, doc);
    } on Object {
      // ServerException, FormatException or a TypeError from a bad column.
      throw const CacheException('Malformed cached ride');
    }
  }
}
