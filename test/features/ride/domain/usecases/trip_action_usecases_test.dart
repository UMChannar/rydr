import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/services/share_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/usecases/call_emergency.dart';
import 'package:rydr/features/ride/domain/usecases/dial_phone.dart';
import 'package:rydr/features/ride/domain/usecases/open_directions.dart';
import 'package:rydr/features/ride/domain/usecases/share_text.dart';

class _MockLauncher extends Mock implements ExternalLauncher {}

class _MockShare extends Mock implements ShareService {}

void main() {
  late _MockLauncher launcher;
  late _MockShare share;
  const point = Coordinates(33.6938, 73.0652);

  setUpAll(() => registerFallbackValue(point));

  setUp(() {
    launcher = _MockLauncher();
    share = _MockShare();
  });

  group('DialPhone', () {
    test('is Ok when the phone app opens', () async {
      when(() => launcher.dial('+920000000000')).thenAnswer((_) async => true);

      final result = await DialPhone(launcher)('+920000000000');

      expect(result, isA<Ok<void>>());
      verify(() => launcher.dial('+920000000000')).called(1);
    });

    test('is a failure with a friendly message when it cannot open', () async {
      when(() => launcher.dial(any())).thenAnswer((_) async => false);

      final result = await DialPhone(launcher)('+920000000000');

      expect(
        result,
        const Err<void>(UnexpectedFailure("Couldn't open the phone app.")),
      );
    });
  });

  group('CallEmergency', () {
    test('dials the emergency number', () async {
      when(() => launcher.dial(any())).thenAnswer((_) async => true);

      final result = await CallEmergency(launcher)(const NoParams());

      expect(result, isA<Ok<void>>());
      verify(() => launcher.dial(AppConstants.emergencyNumber)).called(1);
      expect(AppConstants.emergencyNumber, '15');
    });

    test('is a failure when the phone app cannot open', () async {
      when(() => launcher.dial(any())).thenAnswer((_) async => false);

      final result = await CallEmergency(launcher)(const NoParams());

      expect(result, isA<Err<void>>());
    });
  });

  group('OpenDirections', () {
    test('is Ok when maps opens', () async {
      when(
        () => launcher.openDirections(point),
      ).thenAnswer((_) async => true);

      final result = await OpenDirections(launcher)(point);

      expect(result, isA<Ok<void>>());
      verify(() => launcher.openDirections(point)).called(1);
    });

    test('is a failure when maps cannot open', () async {
      when(
        () => launcher.openDirections(any()),
      ).thenAnswer((_) async => false);

      final result = await OpenDirections(launcher)(point);

      expect(
        result,
        const Err<void>(UnexpectedFailure("Couldn't open maps.")),
      );
    });
  });

  group('ShareText', () {
    test('is Ok when the share sheet opens', () async {
      when(() => share.shareText('hi')).thenAnswer((_) async => true);

      final result = await ShareText(share)('hi');

      expect(result, isA<Ok<void>>());
      verify(() => share.shareText('hi')).called(1);
    });

    test('is a failure when the share sheet cannot open', () async {
      when(() => share.shareText(any())).thenAnswer((_) async => false);

      final result = await ShareText(share)('hi');

      expect(
        result,
        const Err<void>(UnexpectedFailure("Couldn't open sharing.")),
      );
    });
  });
}
