import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/polyline_decoder.dart';

void main() {
  const googleExample = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';

  void expectPoints(List<Coordinates> actual, List<(double, double)> expected) {
    expect(actual, hasLength(expected.length));
    for (var i = 0; i < expected.length; i++) {
      expect(actual[i].latitude, closeTo(expected[i].$1, 1e-9));
      expect(actual[i].longitude, closeTo(expected[i].$2, 1e-9));
    }
  }

  test('an empty string has no points', () {
    expect(PolylineDecoder.decode(''), isEmpty);
  });

  test('"??" is the origin', () {
    expectPoints(PolylineDecoder.decode('??'), [(0, 0)]);
  });

  test('decodes the Google example at precision 5', () {
    expectPoints(PolylineDecoder.decode(googleExample, precision: 5), [
      (38.5, -120.2),
      (40.7, -120.95),
      (43.252, -126.453),
    ]);
  });

  test('decodes the same input at precision 6 by default', () {
    expectPoints(PolylineDecoder.decode(googleExample), [
      (3.85, -12.02),
      (4.07, -12.095),
      (4.3252, -12.6453),
    ]);
  });

  test('a truncated string throws a FormatException', () {
    expect(
      () => PolylineDecoder.decode('_p~iF~ps|U_ulL'),
      throwsFormatException,
    );
    expect(() => PolylineDecoder.decode('_p~iF'), throwsFormatException);
  });

  test('a character outside the alphabet throws a FormatException', () {
    expect(() => PolylineDecoder.decode('  '), throwsFormatException);
  });
}
