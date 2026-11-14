import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rydr/core/utils/clock.dart';

/// Rebuilds [builder] with the current time every [interval], for countdowns
/// and elapsed timers.
class ClockTick extends StatefulWidget {
  const ClockTick({
    super.key,
    this.interval = const Duration(seconds: 1),
    this.clock = const SystemClock(),
    required this.builder,
  });

  final Duration interval;
  final Clock clock;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<ClockTick> createState() => _ClockTickState();
}

class _ClockTickState extends State<ClockTick> {
  late DateTime _now = widget.clock.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(ClockTick oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interval != widget.interval) _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) {
      setState(() => _now = widget.clock.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _now);
}
