import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/share_plus_share_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:share_plus/share_plus.dart';

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockLogger logger;

  setUp(() => logger = _MockLogger());

  for (final status in ShareResultStatus.values) {
    test('a $status result counts as success', () async {
      ShareParams? received;
      final service = SharePlusShareService(
        logger: logger,
        share: (params) async {
          received = params;
          return ShareResult('', status);
        },
      );

      expect(await service.shareText('hello'), isTrue);
      expect(received?.text, 'hello');
    });
  }

  test('an exception returns false and logs only the type', () async {
    final service = SharePlusShareService(
      logger: logger,
      share: (_) async =>
          throw PlatformException(code: 'x', message: 'secret text'),
    );

    expect(await service.shareText('secret text'), isFalse);
    final message =
        verify(() => logger.warning(captureAny())).captured.single as String;
    expect(message, contains('PlatformException'));
    expect(message, isNot(contains('secret')));
  });
}
