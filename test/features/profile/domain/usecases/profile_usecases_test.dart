import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/photo_picker.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/pick_profile_photo.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile_params.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';
import 'package:rydr/features/profile/domain/usecases/watch_user_profile.dart';

import '../../profile_fixtures.dart';

class _MockRepository extends Mock implements UserProfileRepository {}

class _MockPicker extends Mock implements PhotoPicker {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('WatchUserProfile delegates with the uid', () async {
    when(
      () => repository.watchProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileRider)));

    final results = await WatchUserProfile(repository)('uid-1').toList();

    expect((results.single as Ok).value, testProfileRider);
  });

  test('SetUserRole delegates and passes Ok through', () async {
    when(
      () => repository.setRole(uid: 'uid-1', role: UserRole.driver),
    ).thenAnswer((_) async => const Ok(null));

    final result = await SetUserRole(repository)(
      const SetUserRoleParams(uid: 'uid-1', role: UserRole.driver),
    );

    expect(result, isA<Ok<void>>());
  });

  test('SetUserRole passes Err through', () async {
    when(
      () => repository.setRole(uid: 'uid-1', role: UserRole.rider),
    ).thenAnswer((_) async => const Err(ServerFailure()));

    final result = await SetUserRole(repository)(
      const SetUserRoleParams(uid: 'uid-1', role: UserRole.rider),
    );

    expect((result as Err).failure, const ServerFailure());
  });

  test('SetUserRoleParams compares by value', () {
    expect(
      const SetUserRoleParams(uid: 'a', role: UserRole.rider),
      const SetUserRoleParams(uid: 'a', role: UserRole.rider),
    );
  });

  group('SaveUserProfile', () {
    late SaveUserProfile save;

    setUp(() {
      registerFallbackValue(testProfileRider);
      save = SaveUserProfile(repository, const ProfileValidator());
      when(
        () => repository.saveProfile(
          any(),
          newPhotoPath: any(named: 'newPhotoPath'),
        ),
      ).thenAnswer((_) async => const Ok(null));
    });

    UserProfile savedProfile() =>
        verify(
              () => repository.saveProfile(
                captureAny(),
                newPhotoPath: any(named: 'newPhotoPath'),
              ),
            ).captured.single
            as UserProfile;

    test(
      'an invalid draft returns a ValidationFailure without saving',
      () async {
        final result = await save(
          const SaveUserProfileParams(
            uid: 'uid-1',
            draft: ProfileDraft(role: UserRole.rider, name: ''),
          ),
        );

        expect(
          (result as Err).failure,
          const ValidationFailure('Please fix the highlighted fields.'),
        );
        verifyNever(
          () => repository.saveProfile(
            any(),
            newPhotoPath: any(named: 'newPhotoPath'),
          ),
        );
      },
    );

    test('a draft without a role is rejected', () async {
      final result = await save(
        const SaveUserProfileParams(
          uid: 'uid-1',
          draft: ProfileDraft(name: 'Sara'),
        ),
      );

      expect((result as Err).failure, isA<ValidationFailure>());
    });

    test('an incomplete driver draft is rejected', () async {
      final result = await save(
        const SaveUserProfileParams(
          uid: 'uid-1',
          draft: ProfileDraft(role: UserRole.driver, name: 'Imran'),
        ),
      );

      expect((result as Err).failure, isA<ValidationFailure>());
    });

    test('a valid rider is normalised with no driver details', () async {
      final result = await save(
        const SaveUserProfileParams(
          uid: 'uid-1',
          draft: ProfileDraft(
            role: UserRole.rider,
            name: '  Sara   Ahmed ',
            email: ' sara@example.com ',
          ),
        ),
      );

      expect(result, isA<Ok<void>>());
      expect(
        savedProfile(),
        const UserProfile(
          uid: 'uid-1',
          role: UserRole.rider,
          name: 'Sara Ahmed',
          email: 'sara@example.com',
        ),
      );
    });

    test('a blank rider email becomes null', () async {
      await save(
        const SaveUserProfileParams(uid: 'uid-1', draft: validRiderDraft),
      );

      expect(savedProfile().email, isNull);
    });

    test('a valid driver gets normalised cnic and plate', () async {
      await save(
        SaveUserProfileParams(
          uid: 'uid-1',
          draft: validDriverDraft.copyWith(
            cnic: '6110148291735',
            plate: ' leb  4821 ',
            licenceNumber: 'ict-2019-88214',
          ),
        ),
      );

      expect(savedProfile(), completeDriverProfile);
    });

    test('a driver email is dropped', () async {
      await save(
        SaveUserProfileParams(
          uid: 'uid-1',
          draft: validDriverDraft.copyWith(email: 'imran@example.com'),
        ),
      );

      expect(savedProfile().email, isNull);
    });

    test('the new photo path is passed to the repository', () async {
      await save(
        SaveUserProfileParams(
          uid: 'uid-1',
          draft: validRiderDraft.copyWith(newPhotoPath: '/tmp/p.jpg'),
        ),
      );

      verify(
        () => repository.saveProfile(any(), newPhotoPath: '/tmp/p.jpg'),
      ).called(1);
    });

    test('a repository failure is passed through', () async {
      when(
        () => repository.saveProfile(
          any(),
          newPhotoPath: any(named: 'newPhotoPath'),
        ),
      ).thenAnswer((_) async => const Err(ServerFailure()));

      final result = await save(
        const SaveUserProfileParams(uid: 'uid-1', draft: validRiderDraft),
      );

      expect((result as Err).failure, const ServerFailure());
    });
  });

  group('PickProfilePhoto', () {
    late _MockPicker picker;
    late PickProfilePhoto pick;

    setUp(() {
      picker = _MockPicker();
      final logger = _MockLogger();
      when(
        () => logger.error(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).thenReturn(null);
      pick = PickProfilePhoto(picker, logger);
    });

    test('returns the picked path', () async {
      when(
        () => picker.pick(PhotoSource.gallery),
      ).thenAnswer((_) async => '/tmp/a.jpg');

      final result = await pick(PhotoSource.gallery);

      expect((result as Ok<String?>).value, '/tmp/a.jpg');
    });

    test('a cancelled pick is Ok(null)', () async {
      when(() => picker.pick(PhotoSource.camera)).thenAnswer((_) async => null);

      final result = await pick(PhotoSource.camera);

      expect((result as Ok<String?>).value, isNull);
    });

    test('a plugin error becomes an Err', () async {
      when(() => picker.pick(PhotoSource.camera)).thenThrow(StateError('x'));

      final result = await pick(PhotoSource.camera);

      expect((result as Err).failure, isA<UnexpectedFailure>());
    });
  });
}
