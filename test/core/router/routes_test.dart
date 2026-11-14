import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/router/routes.dart';

void main() {
  test('the driver trip location nests the ride id under the driver home', () {
    expect(Routes.driverTrip('abc'), '/driver/trip/abc');
    expect(
      Routes.driverTrip('abc'),
      '${Routes.driverHome}/${Routes.driverTripSegment.replaceFirst(':${Routes.rideIdParam}', 'abc')}',
    );
  });
}
