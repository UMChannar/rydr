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
}
