import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

void main() {
  test('only a finished ride is terminal', () {
    const terminal = {
      RideStatus.completed,
      RideStatus.cancelledByRider,
      RideStatus.cancelledByDriver,
      RideStatus.noDriverFound,
    };
    for (final status in RideStatus.values) {
      expect(status.isTerminal, terminal.contains(status), reason: '$status');
    }
  });

  test('only completed and cancelled rides show in history', () {
    const shown = {
      RideStatus.completed,
      RideStatus.cancelledByRider,
      RideStatus.cancelledByDriver,
    };
    for (final status in RideStatus.values) {
      expect(status.showsInHistory, shown.contains(status), reason: '$status');
    }
  });
}
