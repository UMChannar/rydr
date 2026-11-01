import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/database/db_change_notifier.dart';

void main() {
  late DbChangeNotifier notifier;

  setUp(() => notifier = DbChangeNotifier());
  tearDown(() => notifier.dispose());

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  test('supports multiple listeners', () async {
    final a = <String>[];
    final b = <String>[];
    final subA = notifier.changes.listen(a.add);
    final subB = notifier.changes.listen(b.add);

    notifier.notify('t');
    await pump();

    expect(a, ['t']);
    expect(b, ['t']);
    await subA.cancel();
    await subB.cancel();
  });

  test('notify after dispose does not throw', () async {
    await notifier.dispose();

    expect(() => notifier.notify('t'), returnsNormally);
  });

  group('watch', () {
    test('emits initial value and re-queries on matching table', () async {
      var n = 0;
      final values = <int>[];
      final sub = notifier.watch('t', () async => ++n).listen(values.add);

      await pump();
      notifier.notify('t');
      await pump();

      expect(values, [1, 2]);
      await sub.cancel();
    });

    test('ignores other tables', () async {
      var n = 0;
      final values = <int>[];
      final sub = notifier.watch('t', () async => ++n).listen(values.add);

      await pump();
      notifier.notify('other');
      await pump();

      expect(values, [1]);
      await sub.cancel();
    });

    test('forwards query errors', () async {
      final errors = <Object>[];
      final sub = notifier
          .watch<int>('t', () async => throw StateError('x'))
          .listen((_) {}, onError: errors.add);

      await pump();

      expect(errors.single, isA<StateError>());
      await sub.cancel();
    });

    test('runs a second query when notified during a running one', () async {
      final gate = Completer<int>();
      var calls = 0;
      final values = <int>[];
      final sub = notifier
          .watch('t', () {
            calls++;
            return calls == 1 ? gate.future : Future.value(2);
          })
          .listen(values.add);

      await pump();
      notifier.notify('t');
      await pump();
      gate.complete(1);
      await pump();

      expect(calls, 2);
      expect(values, unorderedEquals([1, 2]));
      await sub.cancel();
    });

    test('closes when the notifier is disposed', () async {
      var done = false;
      notifier
          .watch('t', () async => 1)
          .listen((_) {}, onDone: () => done = true);
      await pump();

      await notifier.dispose();
      await pump();

      expect(done, isTrue);
    });

    test('dispose completes with a never-listened or paused stream', () async {
      notifier.watch('t', () async => 1);
      final paused = notifier.watch('t', () async => 2).listen((_) {});
      await pump();
      paused.pause();

      await notifier.dispose().timeout(const Duration(seconds: 1));
      await paused.cancel();
    });

    test('watch after dispose emits nothing and closes', () async {
      await notifier.dispose();
      final values = await notifier.watch('t', () async => 1).toList();
      expect(values, isEmpty);
    });

    test('stops after cancel', () async {
      var n = 0;
      final values = <int>[];
      final sub = notifier.watch('t', () async => ++n).listen(values.add);
      await pump();
      await sub.cancel();

      notifier.notify('t');
      await pump();

      expect(values, [1]);
      expect(n, 1);
    });
  });
}
