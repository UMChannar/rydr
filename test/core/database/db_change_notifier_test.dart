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
