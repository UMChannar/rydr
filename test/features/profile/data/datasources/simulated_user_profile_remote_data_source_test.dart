import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/features/profile/data/datasources/simulated_user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../../../helpers/fake_secure_storage.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  const key = SecureStorageKeys.simulatedUserProfiles;

  late FakeSecureStorage storage;

  SimulatedUserProfileRemoteDataSource create() =>
      SimulatedUserProfileRemoteDataSource(
        secureStorage: storage,
        latency: Duration.zero,
      );

  setUp(() => storage = FakeSecureStorage());

  test('an unknown uid reads as null', () async {
    expect(await create().watchProfile('uid-1').first, isNull);
  });

  test('setRole persists and an open watch emits the new role', () async {
    final source = create();
    final emitted = <UserRole?>[];
    final sub = source
        .watchProfile('uid-1')
        .listen((m) => emitted.add(m?.role));
    await settle();

    await source.setRole('uid-1', UserRole.driver);
    await settle();
    await sub.cancel();

    expect(emitted, [null, UserRole.driver]);
    expect(storage.values[key], contains('driver'));
  });

  test('a write during the initial read is still observed', () async {
    final source = create();
    final firstRead = Completer<void>();
    storage.readGate = firstRead.future;
    final emitted = <UserRole?>[];
    final sub = source
        .watchProfile('uid-1')
        .listen((m) => emitted.add(m?.role));
    await settle();
    expect(storage.readCount, 1);
    expect(emitted, isEmpty);

    storage.readGate = null;
    await source.setRole('uid-1', UserRole.driver);
    await settle();

    expect(emitted, [UserRole.driver]);

    firstRead.complete();
    await settle();

    // The older initial read finished last but must not overwrite the role.
    expect(emitted, [UserRole.driver]);
    await sub.cancel();
  });

  test('a new instance on the same storage reads the role', () async {
    await create().setRole('uid-1', UserRole.rider);

    final model = await create().watchProfile('uid-1').first;

    expect(model?.role, UserRole.rider);
  });

  test('a second setRole throws a ServerException', () async {
    final source = create();
    await source.setRole('uid-1', UserRole.rider);

    expect(
      source.setRole('uid-1', UserRole.driver),
      throwsA(isA<ServerException>()),
    );
    expect((await source.watchProfile('uid-1').first)?.role, UserRole.rider);
  });

  test('uids are isolated', () async {
    final source = create();
    await source.setRole('uid-1', UserRole.rider);
    await source.setRole('uid-2', UserRole.driver);

    expect((await source.watchProfile('uid-1').first)?.role, UserRole.rider);
    expect((await source.watchProfile('uid-2').first)?.role, UserRole.driver);
    expect(await source.watchProfile('uid-3').first, isNull);
  });

  test('a change for another uid does not emit', () async {
    final source = create();
    final emitted = <Object?>[];
    final sub = source.watchProfile('uid-1').listen(emitted.add);
    await settle();

    await source.setRole('uid-2', UserRole.driver);
    await settle();
    await sub.cancel();

    expect(emitted, [null]);
  });

  test('malformed JSON throws a ServerException', () async {
    storage.values[key] = '{not json';

    expect(
      create().setRole('uid-1', UserRole.rider),
      throwsA(isA<ServerException>()),
    );
    expect(
      create().watchProfile('uid-1').first,
      throwsA(isA<ServerException>()),
    );
  });

  test('a malformed profile entry throws a ServerException', () async {
    storage.values[key] = '{"uid-1": "oops"}';

    expect(
      create().watchProfile('uid-1').first,
      throwsA(isA<ServerException>()),
    );
  });

  test('a failed read does not end the stream', () async {
    storage.values[key] = '{not json';
    final source = create();
    final emitted = <Object?>[];
    final sub = source
        .watchProfile('uid-1')
        .listen(emitted.add, onError: emitted.add);
    await settle();
    storage.values.remove(key);

    await source.setRole('uid-1', UserRole.rider);
    await settle();
    await sub.cancel();

    expect(emitted.first, isA<ServerException>());
    expect(emitted.length, 2);
  });

  test(
    'dispose closes the change stream and later writes do not throw',
    () async {
      final source = create();
      await source.onDispose();

      await source.setRole('uid-1', UserRole.rider);
    },
  );
}
