import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../profile_fixtures.dart';

class _MockRemote extends Mock implements UserProfileRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late UserProfileRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = UserProfileRepositoryImpl(remote: remote, logger: logger);
  });

  group('watchProfile', () {
    test('maps a model to an entity', () async {
      when(() => remote.watchProfile('uid-1')).thenAnswer(
        (_) => Stream.value(
          const UserProfileModel(uid: 'uid-1', role: UserRole.driver),
        ),
      );

      final results = await repository.watchProfile('uid-1').toList();

      expect((results.single as Ok<UserProfile>).value, testProfileDriver);
    });

    test('null becomes a profile without a role', () async {
      when(
        () => remote.watchProfile('uid-1'),
      ).thenAnswer((_) => Stream.value(null));

      final results = await repository.watchProfile('uid-1').toList();

      expect((results.single as Ok<UserProfile>).value, testProfileNoRole);
    });

    test('a stream error becomes a failure', () async {
      when(
        () => remote.watchProfile('uid-1'),
      ).thenAnswer((_) => Stream.error(const CacheException()));

      final results = await repository.watchProfile('uid-1').toList();

      expect(
        (results.single as Err<UserProfile>).failure,
        const CacheFailure(),
      );
    });
  });

  group('setRole', () {
    test('success returns Ok', () async {
      when(
        () => remote.setRole('uid-1', UserRole.rider),
      ).thenAnswer((_) async {});

      final result = await repository.setRole(
        uid: 'uid-1',
        role: UserRole.rider,
      );

      expect(result, isA<Ok<void>>());
    });

    test('a ServerException becomes a ServerFailure', () async {
      when(
        () => remote.setRole('uid-1', UserRole.rider),
      ).thenThrow(const ServerException());

      final result = await repository.setRole(
        uid: 'uid-1',
        role: UserRole.rider,
      );

      expect((result as Err).failure, const ServerFailure());
    });

    test('anything else becomes an UnexpectedFailure', () async {
      when(
        () => remote.setRole('uid-1', UserRole.rider),
      ).thenThrow(StateError('x'));

      final result = await repository.setRole(
        uid: 'uid-1',
        role: UserRole.rider,
      );

      expect((result as Err).failure, isA<UnexpectedFailure>());
    });
  });

  group('saveProfile', () {
    setUpAll(() => registerFallbackValue(const UserProfileModel(uid: 'x')));

    test('success returns Ok and sends a model without a photo', () async {
      when(
        () => remote.saveProfile(
          any(),
          newPhotoPath: any(named: 'newPhotoPath'),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.saveProfile(completeDriverProfile);

      expect(result, isA<Ok<void>>());
      final model =
          verify(
                () => remote.saveProfile(
                  captureAny(),
                  newPhotoPath: captureAny(named: 'newPhotoPath'),
                ),
              ).captured
              as List<Object?>;
      expect((model[0] as UserProfileModel).toEntity(), completeDriverProfile);
      expect(model[1], isNull);
    });

    test('forwards the new photo path', () async {
      when(
        () => remote.saveProfile(
          any(),
          newPhotoPath: any(named: 'newPhotoPath'),
        ),
      ).thenAnswer((_) async {});

      await repository.saveProfile(
        completeRiderProfile,
        newPhotoPath: '/tmp/a.jpg',
      );

      verify(
        () => remote.saveProfile(any(), newPhotoPath: '/tmp/a.jpg'),
      ).called(1);
    });

    test('a ServerException becomes a ServerFailure', () async {
      when(
        () => remote.saveProfile(
          any(),
          newPhotoPath: any(named: 'newPhotoPath'),
        ),
      ).thenThrow(const ServerException());

      final result = await repository.saveProfile(completeRiderProfile);

      expect((result as Err).failure, const ServerFailure());
    });
  });
}
