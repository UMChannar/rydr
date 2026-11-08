import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/services/trip_length_rule.dart';

void main() {
  const origin = Coordinates(33.7, 73.05);

  test('identical points are too short', () {
    expect(TripLengthRule.isTooShort(origin, origin), isTrue);
  });

  test('about 55 m is too short', () {
    expect(
      TripLengthRule.isTooShort(origin, const Coordinates(33.7005, 73.05)),
      isTrue,
    );
  });

  test('about 111 m is long enough', () {
    expect(
      TripLengthRule.isTooShort(origin, const Coordinates(33.701, 73.05)),
      isFalse,
    );
  });

  test('a multi-kilometre trip is long enough', () {
    expect(
      TripLengthRule.isTooShort(origin, const Coordinates(33.75, 73.1)),
      isFalse,
    );
  });
}
