import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/polyline_decoder.dart';
import 'package:rydr/core/utils/polyline_encoder.dart';

void main() {
  const googleExample = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';
  const googlePoints = [
    Coordinates(38.5, -120.2),
    Coordinates(40.7, -120.95),
    Coordinates(43.252, -126.453),
  ];

  test('an empty list encodes to an empty string', () {
    expect(PolylineEncoder.encode(const []), '');
  });

  test('the origin encodes to "??"', () {
    expect(PolylineEncoder.encode(const [Coordinates(0, 0)]), '??');
  });

  test('encodes the Google example at precision 5', () {
    expect(
      PolylineEncoder.encode(googlePoints, precision: 5),
      googleExample,
    );
  });

  group('decoding what was encoded gives the points back', () {
    final cases = <String, ({List<Coordinates> points, int precision})>{
      'Google example, precision 5': (points: googlePoints, precision: 5),
      'Google example, precision 6': (points: googlePoints, precision: 6),
      'a single point': (
        points: const [Coordinates(33.6844, 73.0479)],
        precision: 6,
      ),
      'negative and positive deltas': (
        points: const [
          Coordinates(33.684422, 73.047885),
          Coordinates(33.684001, 73.049002),
          Coordinates(33.690111, 73.040111),
          Coordinates(-33.5, -73.25),
        ],
        precision: 6,
      ),
      'the extremes': (
        points: const [Coordinates(90, 180), Coordinates(-90, -180)],
        precision: 6,
      ),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () {
        final encoded = PolylineEncoder.encode(
          value.points,
          precision: value.precision,
        );
        final decoded = PolylineDecoder.decode(
          encoded,
          precision: value.precision,
        );

        expect(decoded, hasLength(value.points.length));
        for (var i = 0; i < decoded.length; i++) {
          expect(decoded[i].latitude, closeTo(value.points[i].latitude, 1e-9));
          expect(
            decoded[i].longitude,
            closeTo(value.points[i].longitude, 1e-9),
          );
        }
      });
    }
  });
}
