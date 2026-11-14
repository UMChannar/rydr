import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';

void main() {
  const center = Coordinates(33.7, 73.05);

  test('defaults to a 5 km radius and compares by value', () {
    const query = OpenRideRequestsQuery(
      center: center,
      rideType: RideType.bike,
    );

    expect(query.radiusMeters, 5000);
    expect(
      query,
      const OpenRideRequestsQuery(center: center, rideType: RideType.bike),
    );
    expect(
      query,
      isNot(
        const OpenRideRequestsQuery(
          center: center,
          rideType: RideType.comfort,
        ),
      ),
    );
  });

  test('toString hides the location', () {
    const query = OpenRideRequestsQuery(
      center: center,
      rideType: RideType.bike,
    );

    expect(query.toString(), 'OpenRideRequestsQuery(bike)');
  });
}
