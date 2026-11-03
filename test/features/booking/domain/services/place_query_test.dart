import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/services/place_query.dart';

void main() {
  group('normalize', () {
    const cases = {
      '': '',
      '   ': '',
      '  centaurus ': 'centaurus',
      'f-7   markaz': 'f-7 markaz',
      'a\tb\nc': 'a b c',
    };
    cases.forEach((input, expected) {
      test('"$input" becomes "$expected"', () {
        expect(PlaceQuery.normalize(input), expected);
      });
    });
  });

  group('isSearchable', () {
    const cases = {
      '': false,
      'a': false,
      ' a ': false,
      'ab': true,
      'a  b': true,
      '   ab   ': true,
    };
    cases.forEach((input, expected) {
      test('"$input" is $expected', () {
        expect(PlaceQuery.isSearchable(input), expected);
      });
    });
  });
}
