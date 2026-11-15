/// What a refresh can tell its `_cacheFirst` stream.
class CacheFirstRefresh<R> {
  const CacheFirstRefresh({
    required this.markFresh,
    required this.settle,
    required this.emit,
    required this.isActive,
  });

  /// The backend answered: an empty cache now means "no rides". Call before
  /// writing the cache, whose change re-emits.
  final void Function() markFresh;

  /// Like [markFresh] when nothing is written: emits the empty value if the
  /// cache is empty.
  final void Function() settle;

  /// Emits a value that is not cached.
  final void Function(R value) emit;

  /// False once the listener cancelled. A refresh that is still in flight must
  /// then return before [markFresh] and before any cache write.
  final bool Function() isActive;
}
