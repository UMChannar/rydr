import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/features/profile/data/datasources/simulated_user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../../../helpers/fake_secure_storage.dart';
import '../../profile_fixtures.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  const key = SecureStorageKeys.simulatedUserProfiles;

  late FakeSecureStorage storage;
  late Directory documents;
  late Directory scratch;

  SimulatedUserProfileRemoteDataSource create() =>
      SimulatedUserProfileRemoteDataSource(
        secureStorage: storage,
        documentsPath: () async => documents.path,
        latency: Duration.zero,
      );

  setUp(() async {
    storage = FakeSecureStorage();
    scratch = await Directory.systemTemp.createTemp('profile_test');
    documents = Directory(p.join(scratch.path, 'documents'));
  });

  tearDown(() => scratch.delete(recursive: true));

  File pickedPhoto([String content = 'jpeg']) =>
      File(p.join(scratch.path, 'picked.jpg'))..writeAsStringSync(content);

  UserProfileModel riderModel() => const UserProfileModel(
    uid: 'uid-1',
    role: UserRole.rider,
    name: 'Sara Ahmed',
    email: 'sara@example.com',
  );

  File storedFile(UserProfileModel? model) =>
      File.fromUri(Uri.parse(model!.photoUrl!));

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

  group('saveProfile', () {
    test('persists the details and an open watch emits them', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.rider);
      final emitted = <UserProfileModel?>[];
      final sub = source.watchProfile('uid-1').listen(emitted.add);
      await settle();

      await source.saveProfile(riderModel());
      await settle();
      await sub.cancel();

      expect(emitted.last?.name, 'Sara Ahmed');
      expect(emitted.last?.email, 'sara@example.com');
      expect(emitted.last?.role, UserRole.rider);
      expect(emitted.last?.photoUrl, isNull);
    });

    test('persists driver details', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.driver);

      await source.saveProfile(
        UserProfileModel.fromEntity(completeDriverProfile),
      );

      final model = await create().watchProfile('uid-1').first;
      expect(model?.toEntity(), completeDriverProfile);
    });

    test('throws when no role is stored', () async {
      expect(
        create().saveProfile(riderModel()),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws on a role mismatch and keeps the stored role', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.driver);

      await expectLater(
        source.saveProfile(riderModel()),
        throwsA(isA<ServerException>()),
      );

      final model = await source.watchProfile('uid-1').first;
      expect(model?.role, UserRole.driver);
      expect(model?.name, isNull);
    });

    test('copies the photo and reads it back as a file URI', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.rider);

      await source.saveProfile(
        riderModel(),
        newPhotoPath: pickedPhoto('abc').path,
      );

      final model = await source.watchProfile('uid-1').first;
      expect(model!.photoUrl, startsWith('file://'));
      expect(storedFile(model).existsSync(), isTrue);
      expect(storedFile(model).readAsStringSync(), 'abc');
      expect(
        p.dirname(storedFile(model).path),
        p.join(documents.path, 'profile_photos'),
      );
      expect(storage.values[key], isNot(contains(documents.path)));
    });

    test('saving without a new photo keeps the old one', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.rider);
      await source.saveProfile(
        riderModel(),
        newPhotoPath: pickedPhoto().path,
      );
      final before = await source.watchProfile('uid-1').first;

      await source.saveProfile(
        const UserProfileModel(
          uid: 'uid-1',
          role: UserRole.rider,
          name: 'Sara A',
        ),
      );

      final after = await source.watchProfile('uid-1').first;
      expect(after?.name, 'Sara A');
      expect(after?.photoUrl, before?.photoUrl);
      expect(storedFile(after).existsSync(), isTrue);
    });

    test('replacing the photo deletes the previous file', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.rider);
      await source.saveProfile(
        riderModel(),
        newPhotoPath: pickedPhoto('one').path,
      );
      final first = storedFile(await source.watchProfile('uid-1').first);

      await source.saveProfile(
        riderModel(),
        newPhotoPath: pickedPhoto('two').path,
      );

      final second = storedFile(await source.watchProfile('uid-1').first);
      expect(first.existsSync(), isFalse);
      expect(second.existsSync(), isTrue);
      expect(second.readAsStringSync(), 'two');
    });

    test('a failed write keeps the old photo and the stored record', () async {
      final source = create();
      await source.setRole('uid-1', UserRole.rider);
      await source.saveProfile(
        riderModel(),
        newPhotoPath: pickedPhoto('one').path,
      );
      final first = storedFile(await source.watchProfile('uid-1').first);
      final recordBefore = storage.values[key];
      final photosDir = Directory(p.dirname(first.path));
      storage.writeError = StateError('disk full');

      await expectLater(
        source.saveProfile(
          riderModel(),
          newPhotoPath: pickedPhoto('two').path,
        ),
        throwsStateError,
      );

      expect(first.existsSync(), isTrue);
      expect(first.readAsStringSync(), 'one');
      expect(storage.values[key], recordBefore);
      expect(photosDir.listSync(), hasLength(1));
    });

    test('a legacy profile with only a role still reads', () async {
      storage.values[key] = '{"uid-1": {"uid": "uid-1", "role": "rider"}}';

      final model = await create().watchProfile('uid-1').first;

      expect(model?.role, UserRole.rider);
      expect(model?.name, isNull);
      expect(model?.driver, isNull);
    });
  });
}
