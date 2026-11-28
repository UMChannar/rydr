import 'dart:math';

import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// Makes up a believable past for the demo, so the history screens have
/// something to show on first open. Pure data, like [SimulatedRequestFactory]:
/// every ride walks the legal status moves and ends before `clock.now()`.
class SimulatedHistorySeeder {
  SimulatedHistorySeeder({
    required this._factory,
    required this._clock,
    required this._random,
    required this._newId,
  });

  /// The driver's working hours, in local time. Keep in step with the online
  /// shifts the driver feature seeds (`SimulatedSessionSeeder`).
  static const shifts = <({int startHour, int endHour})>[
    (startHour: 9, endHour: 13),
    (startHour: 17, endHour: 21),
  ];

  /// The days of driver history, today included.
  static const driverDays = 7;

  /// Room a ride needs after its request: pickup, wait and the longest trip.
  static const _rideSpan = Duration(minutes: 35);

  static const _toArrival = Duration(minutes: 5);
  static const _toStart = Duration(minutes: 6);

  // sim-driver-1..6, as in the driver directory.
  static const _fleetTypes = [
    RideType.bike,
    RideType.economy,
    RideType.economy,
    RideType.comfort,
    RideType.bike,
    RideType.economy,
  ];

  static const _tips = [5000, 10000, 20000];

  // (days ago, hour, minute, driver 1..6, stars or 0 for cancelled, tip,
  // drop-off place index). The drop-offs make Centaurus Mall (0) the top
  // destination of the completed rides, then F-7 Markaz (4).
  static const _riderTrips = <(int, int, int, int, int, int, int)>[
    (0, 9, 15, 2, 5, 0, 0),
    (1, 18, 40, 4, 5, 10000, 4),
    (2, 13, 5, 1, 4, 0, 0),
    (3, 20, 10, 3, 0, 0, 3),
    (5, 8, 30, 2, 5, 5000, 1),
    (6, 19, 20, 6, -1, 0, 4),
    (8, 12, 45, 5, 3, 0, 6),
    (9, 17, 55, 3, 5, 20000, 0),
  ];

  final SimulatedRequestFactory _factory;
  final Clock _clock;
  final Random _random;
  final String Function() _newId;

  /// Eight rides over the last ten days, one cancelled and one unrated. The
  /// drop-offs are fixed: of the seven completed rides Centaurus Mall comes
  /// three times, F-7 Markaz twice, Faisal Mosque and Giga Mall once.
  List<RideModel> riderHistory(String riderId) {
    final now = _clock.now();
    return [
      for (final (daysAgo, hour, minute, driver, stars, tip, dropoff)
          in _riderTrips)
        _ride(
          riderId: riderId,
          driverId: 'sim-driver-$driver',
          rideType: _fleetTypes[driver - 1],
          requestedAt: _before(
            now,
            _localTime(now, daysAgo: daysAgo, hour: hour, minute: minute),
          ),
          stars: stars,
          tip: tip,
          dropoffPlace: dropoff,
        ),
    ];
  }

  /// Four to seven trips inside each shift of the last seven days, plus a
  /// rider cancel or two. Trips that would end after now are left out.
  List<RideModel> driverHistory(String driverId) {
    final now = _clock.now();
    final rides = <RideModel>[];
    for (var daysAgo = 0; daysAgo < driverDays; daysAgo++) {
      final trips = 4 + _random.nextInt(4);
      for (var s = 0; s < shifts.length; s++) {
        final count = s == 0 ? trips ~/ 2 : trips - trips ~/ 2;
        // Starts leave a full ride span before the shift ends.
        final usable =
            (shifts[s].endHour - shifts[s].startHour) * 60 -
            _rideSpan.inMinutes;
        final slot = usable ~/ count;
        for (var k = 0; k < count; k++) {
          // A ride is at most 34 minutes, so it ends inside its own slot.
          final offset = slot * k + _random.nextInt(slot - 33);
          final at = _localTime(
            now,
            daysAgo: daysAgo,
            hour: shifts[s].startHour,
            minute: offset,
          );
          if (at.isAfter(now.subtract(_rideSpan))) continue;
          rides.add(
            _ride(
              driverId: driverId,
              rideType: RideType.economy,
              requestedAt: at,
              stars: _random.nextInt(6) == 0 ? -1 : _stars(),
              tip: _random.nextInt(4) == 0 ? _tips[_random.nextInt(3)] : 0,
            ),
          );
        }
      }
    }
    for (final (daysAgo, hour, minute) in [
      (2, 10, 10),
      if (_random.nextBool()) (5, 18, 5),
    ]) {
      rides.add(
        _ride(
          driverId: driverId,
          rideType: RideType.economy,
          requestedAt: _localTime(
            now,
            daysAgo: daysAgo,
            hour: hour,
            minute: minute,
          ),
          stars: 0,
        ),
      );
    }
    return rides;
  }

  int _stars() => const [5, 5, 5, 4, 4, 3][_random.nextInt(6)];

  /// A day and time in local time; the local constructor keeps DST honest.
  DateTime _localTime(
    DateTime now, {
    required int daysAgo,
    required int hour,
    required int minute,
  }) {
    final local = now.toLocal();
    return DateTime(local.year, local.month, local.day - daysAgo, hour, minute);
  }

  DateTime _before(DateTime now, DateTime at) {
    final latest = now.subtract(_rideSpan);
    return at.isAfter(latest) ? latest : at;
  }

  /// [stars] 0 makes a ride the rider cancelled after it was accepted, a
  /// negative value a completed ride nobody rated.
  RideModel _ride({
    String? riderId,
    required String driverId,
    required RideType rideType,
    required DateTime requestedAt,
    required int stars,
    int tip = 0,
    int? dropoffPlace,
  }) {
    var ride = _factory
        .build(
          id: _newId(),
          near: AppConstants.defaultMapCenter,
          rideType: rideType,
          requestedAt: requestedAt,
          riderId: riderId,
          dropoffPlace: dropoffPlace,
        )
        .withStatus(RideStatus.accepted, driverId: driverId);
    if (stars == 0) {
      return ride.withStatus(
        RideStatus.cancelledByRider,
        cancelReason: CancelReason.plansChanged,
      );
    }
    final arrivedAt = requestedAt.add(_toArrival);
    final startedAt = requestedAt.add(_toStart);
    final completedAt = startedAt.add(
      Duration(seconds: ride.route.durationSeconds),
    );
    ride = ride
        .withStatus(RideStatus.driverArriving)
        .withStatus(
          RideStatus.driverArrived,
          atMs: arrivedAt.toUtc().millisecondsSinceEpoch,
        )
        .withStatus(
          RideStatus.inProgress,
          atMs: startedAt.toUtc().millisecondsSinceEpoch,
        )
        .withStatus(
          RideStatus.completed,
          atMs: completedAt.toUtc().millisecondsSinceEpoch,
        );
    if (stars < 0) return ride;
    return ride.withReview(
      DriverReviewModel(
        stars: stars,
        tags: _tagsFor(stars),
        ratedAtMs: completedAt
            .add(const Duration(minutes: 1))
            .toUtc()
            .millisecondsSinceEpoch,
      ),
      tip: tip,
    );
  }

  Set<DriverTag> _tagsFor(int stars) => switch (stars) {
    5 => {DriverTag.polite, DriverTag.safeDriving},
    4 => {DriverTag.polite},
    _ => const {},
  };
}
