import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/go_router_refresh_stream.dart';

void main() {
  group('resolveRedirect', () {
    test('returns null with no guards', () {
      expect(resolveRedirect('/a', const []), isNull);
    });

    test('first non-null guard wins', () {
      final result = resolveRedirect('/a', [
        (_) => null,
        (_) => '/b',
        (_) => '/c',
      ]);

      expect(result, '/b');
    });

    test('a target equal to the location gives null', () {
      expect(resolveRedirect('/a', [(_) => '/a']), isNull);
    });
  });

  group('GoRouterRefreshStream', () {
    test('notifies on each event and stops after dispose', () async {
      final controller = StreamController<int>.broadcast();
      addTearDown(controller.close);
      final refresh = GoRouterRefreshStream(controller.stream);
      var count = 0;
      refresh.addListener(() => count++);

      controller.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(count, 1);

      refresh.dispose();
      controller.add(2);
      await Future<void>.delayed(Duration.zero);
      expect(count, 1);
    });
  });
}
