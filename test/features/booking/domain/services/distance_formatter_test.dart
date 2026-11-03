import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/entities/distance_unit.dart';
import 'package:rydr/features/booking/domain/entities/formatted_distance.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';

void main() {
  const m = DistanceUnit.meters;
  const km = DistanceUnit.kilometers;
  final cases = <double, FormattedDistance>{
    0: const FormattedDistance('10', m),
    -5: const FormattedDistance('10', m),
    double.nan: const FormattedDistance('10', m),
    4: const FormattedDistance('10', m),
    14: const FormattedDistance('10', m),
    15: const FormattedDistance('20', m),
    250: const FormattedDistance('250', m),
    994: const FormattedDistance('990', m),
    996: const FormattedDistance('1.0', km),
    1000: const FormattedDistance('1.0', km),
    6440: const FormattedDistance('6.4', km),
    28040: const FormattedDistance('28.0', km),
    99940: const FormattedDistance('99.9', km),
    99960: const FormattedDistance('100', km),
    100000: const FormattedDistance('100', km),
    123600: const FormattedDistance('124', km),
  };
  cases.forEach((meters, expected) {
    test('$meters m is ${expected.amount} ${expected.unit.name}', () {
      expect(DistanceFormatter.format(meters), expected);
    });
  });
}
