import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

import '../../booking_fixtures.dart';

void main() {
  test('toString hides the name, address and coordinates', () {
    final text = centaurus.toString();

    expect(text, isNot(contains('Centaurus')));
    expect(text, isNot(contains('Jinnah')));
    expect(text, isNot(contains('33.7')));
  });

  test('SavedPlace toString hides the place', () {
    final text = const SavedPlace(
      id: '1',
      kind: SavedPlaceKind.home,
      place: centaurus,
    ).toString();

    expect(text, isNot(contains('Centaurus')));
  });

  test('places with the same values are equal', () {
    expect(centaurus, equals(centaurus));
    expect(centaurus, isNot(equals(faisalMosque)));
  });
}
