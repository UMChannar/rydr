import 'dart:async';

/// Emits the table name after each write so reads can be reactive.
///
/// Local datasources call [notify] with their table after every successful
/// write, and expose reads through [watch].
class DbChangeNotifier {
  final _controller = StreamController<String>.broadcast();
  final _outputs = <StreamController<dynamic>>{};

  Stream<String> get changes => _controller.stream;

  void notify(String table) {
    if (!_controller.isClosed) _controller.add(table);
  }

  /// Closes the notifier and every listened stream returned by [watch]. After
  /// this, [notify] does nothing and [watch] returns an empty stream.
  Future<void> dispose() async {
    // Not awaited: a single-subscription close() only completes once the done
    // event is delivered, which never happens while a listener is paused.
    for (final output in _outputs.toList()) {
      unawaited(output.close());
    }
    _outputs.clear();
    await _controller.close();
  }

  /// Emits the result of [query] now and again after every [notify] for
  /// [table].
  ///
  /// The returned stream is single-subscription. Each notification starts its
  /// own query (notifications are not coalesced). Results arrive in order only
  /// because sqflite serializes queries; a [query] that does further async work
  /// after its SQL could deliver a stale result last. The stream closes when
  /// this notifier is disposed.
  Stream<T> watch<T>(String table, Future<T> Function() query) {
    if (_controller.isClosed) return const Stream.empty();
    late final StreamController<T> out;
    StreamSubscription<String>? sub;

    Future<void> run() async {
      try {
        final value = await query();
        if (!out.isClosed) out.add(value);
      } catch (e, st) {
        if (!out.isClosed) out.addError(e, st);
      }
    }

    out = StreamController<T>(
      onListen: () {
        if (_controller.isClosed) {
          out.close();
          return;
        }
        _outputs.add(out);
        sub = changes.where((t) => t == table).listen((_) => run());
        run();
      },
      onCancel: () async {
        _outputs.remove(out);
        await sub?.cancel();
        // Closing an already-closing controller would wait on this callback.
        if (!out.isClosed) await out.close();
      },
    );
    return out.stream;
  }
}
