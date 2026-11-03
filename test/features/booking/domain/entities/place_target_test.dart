import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

void main() {
  group('tryParse', () {
    for (final target in PlaceTarget.values) {
      test('parses ${target.pathSegment}', () {
        expect(PlaceTarget.tryParse(target.pathSegment), target);
      });
    }
    for (final bad in [null, '', 'bogus', 'Home', 'dropoff ']) {
      test('rejects $bad', () {
        expect(PlaceTarget.tryParse(bad), isNull);
      });
    }
  });

  test('savedKind is set only for home and work', () {
    expect(PlaceTarget.home.savedKind, SavedPlaceKind.home);
    expect(PlaceTarget.work.savedKind, SavedPlaceKind.work);
    expect(PlaceTarget.pickup.savedKind, isNull);
    expect(PlaceTarget.dropoff.savedKind, isNull);
  });
}
