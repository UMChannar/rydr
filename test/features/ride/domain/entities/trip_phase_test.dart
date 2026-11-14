import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/trip_phase.dart';

void main() {
  for (final (status, phase) in [
    (RideStatus.requested, TripPhase.searching),
    (RideStatus.accepted, TripPhase.approach),
    (RideStatus.driverArriving, TripPhase.approach),
    (RideStatus.driverArrived, TripPhase.arrived),
    (RideStatus.inProgress, TripPhase.trip),
    (RideStatus.completed, TripPhase.ended),
    (RideStatus.cancelledByRider, TripPhase.ended),
    (RideStatus.cancelledByDriver, TripPhase.ended),
    (RideStatus.noDriverFound, TripPhase.ended),
  ]) {
    test('$status is in the $phase phase', () {
      expect(TripPhase.of(status), phase);
    });
  }

  test(
    'accepted and driverArriving share a phase, so no refit between them',
    () {
      expect(
        TripPhase.of(RideStatus.accepted),
        TripPhase.of(RideStatus.driverArriving),
      );
    },
  );
}
