import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/clock_tick.dart';

import '../../helpers/fake_clock.dart';

void main() {
  Widget build(FakeClock clock, {Duration? interval}) => Directionality(
    textDirection: TextDirection.ltr,
    child: ClockTick(
      clock: clock,
      interval: interval ?? const Duration(seconds: 1),
      builder: (_, now) => Text('${now.second}'),
    ),
  );

  testWidgets('rebuilds with the clock every interval', (tester) async {
    final clock = FakeClock(DateTime.utc(2026, 11, 1, 10, 0, 10));
    await tester.pumpWidget(build(clock));
    expect(find.text('10'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('11'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('a new interval restarts the timer', (tester) async {
    final clock = FakeClock(DateTime.utc(2026, 11, 1, 10, 0, 10));
    await tester.pumpWidget(build(clock));
    await tester.pumpWidget(build(clock, interval: const Duration(seconds: 5)));

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('10'), findsOneWidget);
    clock.advance(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('disposing cancels the timer', (tester) async {
    await tester.pumpWidget(build(FakeClock()));
    await tester.pumpWidget(const SizedBox());
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(const Duration(seconds: 3));
  });
}
