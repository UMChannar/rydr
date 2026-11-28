import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/ticker.dart';

void main() {
  test('countdown(3) emits 2, 1, 0 and completes', () async {
    final values = await const Ticker()
        .countdown(3, interval: const Duration(milliseconds: 1))
        .toList();

    expect(values, [2, 1, 0]);
  });

  test('every emits once per interval until cancelled', () async {
    final ticks = await const Ticker()
        .every(const Duration(milliseconds: 1))
        .take(3)
        .toList();

    expect(ticks, hasLength(3));
  });
}
