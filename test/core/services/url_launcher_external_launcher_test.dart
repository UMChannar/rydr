import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/url_launcher_external_launcher.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockLogger logger;
  late List<(Uri, LaunchMode)> launched;

  setUp(() {
    logger = _MockLogger();
    launched = [];
  });

  UrlLauncherExternalLauncher launcherReturning(bool result) =>
      UrlLauncherExternalLauncher(
        logger: logger,
        launch: (uri, mode) async {
          launched.add((uri, mode));
          return result;
        },
      );

  group('dial', () {
    test('opens a tel: link with the spaces stripped', () async {
      final ok = await launcherReturning(true).dial('+92 300 000 0000');

      expect(ok, isTrue);
      expect(launched.single.$1.toString(), 'tel:+923000000000');
      expect(launched.single.$2, LaunchMode.externalApplication);
    });

    test('dials the short emergency number as is', () async {
      await launcherReturning(true).dial('15');

      expect(launched.single.$1.toString(), 'tel:15');
    });

    test('returns false when nothing could open it', () async {
      expect(await launcherReturning(false).dial('15'), isFalse);
    });

    for (final bad in [
      '',
      '   ',
      'abc',
      '15;phone-context=x',
      '*%2306%23',
      '*#06#',
      '1234567890123456',
    ]) {
      test('rejects "$bad" without launching', () async {
        expect(await launcherReturning(true).dial(bad), isFalse);
        expect(launched, isEmpty);
      });
    }

    for (final (input, uri) in [
      ('15', 'tel:15'),
      ('+92 300 1234567', 'tel:+923001234567'),
      ('(051) 123-4567', 'tel:0511234567'),
    ]) {
      test('accepts "$input" as $uri', () async {
        expect(await launcherReturning(true).dial(input), isTrue);
        expect(launched.single.$1.toString(), uri);
      });
    }

    test('returns false and logs only the type on a platform error', () async {
      final launcher = UrlLauncherExternalLauncher(
        logger: logger,
        launch: (_, _) async =>
            throw PlatformException(code: 'x', message: '+920000000000'),
      );

      expect(await launcher.dial('15'), isFalse);
      final message =
          verify(() => logger.warning(captureAny())).captured.single as String;
      expect(message, contains('PlatformException'));
      expect(message, isNot(contains('+92')));
    });
  });

  group('openDirections', () {
    test('opens Google Maps driving directions with 6 decimals', () async {
      final ok = await launcherReturning(
        true,
      ).openDirections(const Coordinates(33.6938, 73.0652));

      expect(ok, isTrue);
      expect(
        launched.single.$1.toString(),
        'https://www.google.com/maps/dir/?api=1'
        '&destination=33.693800,73.065200&travelmode=driving',
      );
      expect(launched.single.$2, LaunchMode.externalApplication);
    });

    test('returns false when nothing could open it', () async {
      final ok = await launcherReturning(
        false,
      ).openDirections(const Coordinates(1, 2));

      expect(ok, isFalse);
    });

    test('returns false on any exception', () async {
      final launcher = UrlLauncherExternalLauncher(
        logger: logger,
        launch: (_, _) async => throw StateError('boom'),
      );

      expect(await launcher.openDirections(const Coordinates(1, 2)), isFalse);
      verify(() => logger.warning(any())).called(1);
    });
  });
}
