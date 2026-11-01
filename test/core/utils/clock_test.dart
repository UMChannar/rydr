import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/clock.dart';

void main() {
  test('SystemClock returns a UTC time', () {
    expect(const SystemClock().now().isUtc, isTrue);
  });
}
