import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/demo_location_service.dart';
import 'package:rydr/core/services/location_access.dart';
import 'package:rydr/core/services/location_service.dart';

class _MockLocationService extends Mock implements LocationService {}

void main() {
  const fixed = Coordinates(33.6938, 73.0652);
  late _MockLocationService inner;
  late DemoLocationService service;

  setUp(() {
    inner = _MockLocationService();
    service = DemoLocationService(inner, fixed);
  });

  test('position is always the fixed point and never asks the inner', () async {
    expect(await service.watchPosition().first, fixed);
    verifyNever(() => inner.watchPosition());
  });

  test('permission and settings delegate to the inner service', () async {
    when(() => inner.isServiceEnabled()).thenAnswer((_) async => true);
    when(
      () => inner.checkPermission(),
    ).thenAnswer((_) async => LocationAccess.denied);
    when(
      () => inner.requestPermission(),
    ).thenAnswer((_) async => LocationAccess.granted);
    when(() => inner.openAppSettings()).thenAnswer((_) async => true);
    when(() => inner.openLocationSettings()).thenAnswer((_) async => false);

    expect(await service.isServiceEnabled(), isTrue);
    expect(await service.checkPermission(), LocationAccess.denied);
    expect(await service.requestPermission(), LocationAccess.granted);
    expect(await service.openAppSettings(), isTrue);
    expect(await service.openLocationSettings(), isFalse);
  });

  test('Coordinates toString hides the values', () {
    expect(fixed.toString(), isNot(contains('33.69')));
  });
}
