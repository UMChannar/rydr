import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

import '../../booking_fixtures.dart';

Map<String, Object?> _feature({
  Map<String, Object?> properties = const {},
  Object? coordinates = const [73.05, 33.71],
}) => {
  'type': 'Feature',
  'geometry': {'type': 'Point', 'coordinates': coordinates},
  'properties': {'osm_type': 'N', 'osm_id': 42, ...properties},
};

void main() {
  group('fromPhotonFeature', () {
    test('maps a named feature', () {
      final model = PlaceModel.fromPhotonFeature(
        _feature(
          properties: {
            'name': 'Centaurus Mall',
            'housenumber': '12',
            'street': 'Jinnah Avenue',
            'district': 'F-8',
            'city': 'Islamabad',
          },
        ),
      )!;

      expect(model.id, 'osm:N42');
      expect(model.name, 'Centaurus Mall');
      expect(model.address, '12 Jinnah Avenue, F-8, Islamabad');
      expect(model.latitude, 33.71);
      expect(model.longitude, 73.05);
    });

    test('falls back to locality and does not repeat the name', () {
      final model = PlaceModel.fromPhotonFeature(
        _feature(
          properties: {
            'name': 'Islamabad',
            'locality': 'Blue Area',
            'city': 'Islamabad',
          },
        ),
      )!;

      expect(model.address, 'Blue Area');
    });

    test('a street without a name uses the street as the name', () {
      final model = PlaceModel.fromPhotonFeature(
        _feature(properties: {'street': 'Street 7', 'city': 'Islamabad'}),
      )!;

      expect(model.name, 'Street 7');
      expect(model.address, 'Islamabad');
    });

    test('skips features without a name or street', () {
      expect(
        PlaceModel.fromPhotonFeature(
          _feature(properties: {'city': 'Islamabad'}),
        ),
        isNull,
      );
    });

    test('skips malformed features', () {
      expect(PlaceModel.fromPhotonFeature('x'), isNull);
      expect(PlaceModel.fromPhotonFeature(<String, Object?>{}), isNull);
      expect(
        PlaceModel.fromPhotonFeature(
          _feature(properties: {'name': 'A'}, coordinates: const [1]),
        ),
        isNull,
      );
      expect(
        PlaceModel.fromPhotonFeature(
          _feature(properties: {'name': 'A'}, coordinates: const [500, 33]),
        ),
        isNull,
      );
    });
  });

  group('fromNominatimJson', () {
    const at = Coordinates(33.7, 73.05);

    test('keeps the requested coordinates and builds the address', () {
      final model = PlaceModel.fromNominatimJson({
        'name': '',
        'display_name': 'Street 7, F-6, Islamabad, Pakistan',
        'address': {
          'house_number': '5',
          'road': 'Street 7',
          'suburb': 'F-6/3',
          'city': 'Islamabad',
        },
      }, at: at);

      expect(model.id, 'geo:33.70000,73.05000');
      expect(model.name, '5 Street 7');
      expect(model.address, 'F-6/3, Islamabad');
      expect(model.latitude, 33.7);
      expect(model.longitude, 73.05);
    });

    test('prefers the place name', () {
      final model = PlaceModel.fromNominatimJson({
        'name': 'Kohsar Market',
        'address': {'road': 'Street 7', 'city': 'Islamabad'},
      }, at: at);

      expect(model.name, 'Kohsar Market');
      expect(model.address, 'Street 7, Islamabad');
    });

    test('falls back to the first part of display_name', () {
      final model = PlaceModel.fromNominatimJson({
        'display_name': 'Somewhere, Pakistan',
      }, at: at);

      expect(model.name, 'Somewhere');
    });

    test('an empty result is a ServerException', () {
      expect(
        () => PlaceModel.fromNominatimJson(<String, Object?>{}, at: at),
        throwsA(isA<ServerException>()),
      );
    });
  });

  test('seed JSON round trips to an entity', () {
    final model = PlaceModel.fromSeedJson({
      'id': 'seed:centaurus-mall',
      'name': 'Centaurus Mall',
      'address': 'Jinnah Avenue, F-8/4',
      'lat': 33.7081,
      'lon': 73.0507,
    });

    expect(model.toEntity(), centaurus);
    expect(PlaceModel.fromEntity(centaurus), model);
  });

  test('recent row round trip', () {
    final model = PlaceModel.fromEntity(centaurus);

    final row = model.toRecentRow(1234);

    expect(row['last_used_at'], 1234);
    expect(PlaceModel.fromRecentRow(row), model);
  });

  test('toString hides the values', () {
    expect(
      PlaceModel.fromEntity(centaurus).toString(),
      isNot(contains('Centaurus')),
    );
  });
}
