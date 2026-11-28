class Ticker {
  const Ticker();

  /// Emits `from - 1` down to 0, one value per [interval].
  Stream<int> countdown(
    int from, {
    Duration interval = const Duration(seconds: 1),
  }) => Stream.periodic(interval, (i) => from - i - 1).take(from);

  /// Emits once per [interval], forever.
  Stream<void> every(Duration interval) => Stream<void>.periodic(interval);
}
