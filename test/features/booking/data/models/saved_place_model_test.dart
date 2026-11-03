import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/data/models/saved_place_model.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

import '../../booking_fixtures.dart';

void main() {
  test('maps a row to an entity', () {
    final model = SavedPlaceModel.fromRow({
      'id': 'row-1',
      'kind': 'work',
      'place_id': 'seed:centaurus-mall',
      'name': 'Centaurus Mall',
      'address': 'Jinnah Avenue, F-8/4',
      'latitude': 33.7081,
      'longitude': 73.0507,
      'created_at': 1,
      'updated_at': 2,
    });

    final entity = model.toEntity();

    expect(entity.id, 'row-1');
    expect(entity.kind, SavedPlaceKind.work);
    expect(entity.place, centaurus);
  });

  test('an unknown kind throws', () {
    expect(
      () => SavedPlaceModel.fromRow({
        'id': '1',
        'kind': 'gym',
        'place_id': 'p',
        'name': 'n',
        'address': 'a',
        'latitude': 1,
        'longitude': 2,
      }),
      throwsArgumentError,
    );
  });

  test('toString hides the values', () {
    final model = SavedPlaceModel.fromRow({
      'id': '1',
      'kind': 'home',
      'place_id': 'p',
      'name': 'Secret House',
      'address': 'a',
      'latitude': 1.0,
      'longitude': 2.0,
    });

    expect(model.toString(), isNot(contains('Secret')));
  });
}
