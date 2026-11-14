import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/ride_state_machine.dart';

void main() {
  const allowed = <(RideStatus, RideStatus)>{
    (RideStatus.requested, RideStatus.accepted),
    (RideStatus.requested, RideStatus.cancelledByRider),
    (RideStatus.requested, RideStatus.noDriverFound),
    (RideStatus.accepted, RideStatus.driverArriving),
    (RideStatus.accepted, RideStatus.cancelledByRider),
    (RideStatus.accepted, RideStatus.cancelledByDriver),
    (RideStatus.driverArriving, RideStatus.driverArrived),
    (RideStatus.driverArriving, RideStatus.cancelledByRider),
    (RideStatus.driverArriving, RideStatus.cancelledByDriver),
    (RideStatus.driverArrived, RideStatus.inProgress),
    (RideStatus.driverArrived, RideStatus.cancelledByRider),
    (RideStatus.driverArrived, RideStatus.cancelledByDriver),
    (RideStatus.inProgress, RideStatus.completed),
  };
  for (final from in RideStatus.values) {
    for (final to in RideStatus.values) {
      test('${from.name} -> ${to.name}', () {
        expect(
          RideStateMachine.canTransition(from, to),
          allowed.contains((from, to)),
        );
      });
    }
  }
}
