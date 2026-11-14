import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';

import '../../driver_fixtures.dart';

void main() {
  final model = DriverLocationModel.fromEntity(
    sampleDriverLocation,
    updatedAtMs: 1000,
    isOnline: true,
  );

  test('toMap writes the drivers document fields', () {
    expect(model.toMap(), {
      'isOnline': true,
      'rideType': 'economy',
      'lat': 33.7,
      'lng': 73.05,
      'heading': 90.0,
      'updatedAt': 1000,
    });
  });

  test('toEntity round-trips the location', () {
    expect(model.toEntity(), sampleDriverLocation);
  });

  test('toString hides the id and position', () {
    expect(model.toString(), isNot(contains(sampleDriverId)));
    expect(model.toString(), isNot(contains('33.7')));
  });
}
