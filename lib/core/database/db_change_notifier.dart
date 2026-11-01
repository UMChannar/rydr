import 'dart:async';

/// Emits the table name after each write so reads can be reactive.
///
/// Local datasources call [notify] with their table after every successful
/// write, and expose reads through [watch].
class DbChangeNotifier {
  final _controller = StreamController<String>.broadcast();

  Stream<String> get changes => _controller.stream;

  void notify(String table) {
    if (!_controller.isClosed) _controller.add(table);
  }

  Future<void> dispose() => _controller.close();

  Stream<T> watch<T>(String table, Future<T> Function() query) {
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
        sub = changes.where((t) => t == table).listen((_) => run());
        run();
      },
      onCancel: () async {
        await sub?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }
}
