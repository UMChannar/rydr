import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockStorage storage;
  late FlutterSecureStorageService service;

  setUp(() {
    storage = _MockStorage();
    service = FlutterSecureStorageService(storage);
  });

  test('delegates read, write, delete and deleteAll', () async {
    when(() => storage.read(key: 'k')).thenAnswer((_) async => 'v');
    when(
      () => storage.write(key: 'k', value: 'v'),
    ).thenAnswer((_) async {});
    when(() => storage.delete(key: 'k')).thenAnswer((_) async {});
    when(() => storage.deleteAll()).thenAnswer((_) async {});

    expect(await service.read('k'), 'v');
    await service.write('k', 'v');
    await service.delete('k');
    await service.deleteAll();

    verify(() => storage.write(key: 'k', value: 'v')).called(1);
    verify(() => storage.delete(key: 'k')).called(1);
    verify(() => storage.deleteAll()).called(1);
  });

  test('PlatformException becomes CacheException without the key', () async {
    when(
      () => storage.read(key: 'secret-key'),
    ).thenThrow(PlatformException(code: 'boom'));

    await expectLater(
      service.read('secret-key'),
      throwsA(
        isA<CacheException>().having(
          (e) => e.message,
          'message',
          allOf(isNot(contains('secret-key')), contains('read')),
        ),
      ),
    );
  });

  test('deleteAll maps PlatformException to CacheException', () async {
    when(() => storage.deleteAll()).thenThrow(PlatformException(code: 'boom'));

    await expectLater(service.deleteAll(), throwsA(isA<CacheException>()));
  });
}
