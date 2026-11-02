import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/pick_profile_photo.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile_params.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';

import '../../profile_fixtures.dart';

class _MockSave extends Mock implements SaveUserProfile {}

class _MockPick extends Mock implements PickProfilePhoto {}

void main() {
  late _MockSave save;
  late _MockPick pick;

  const riderReady = ProfileFormState(
    status: ProfileFormStatus.ready,
    uid: 'uid-1',
    draft: ProfileDraft(role: UserRole.rider),
  );
  const driverReady = ProfileFormState(
    status: ProfileFormStatus.ready,
    uid: 'uid-1',
    draft: ProfileDraft(role: UserRole.driver),
  );

  ProfileFormBloc build() =>
      ProfileFormBloc(save, pick, const ProfileValidator());

  setUpAll(() {
    registerFallbackValue(
      const SaveUserProfileParams(uid: 'x', draft: ProfileDraft()),
    );
    registerFallbackValue(PhotoSource.camera);
  });

  setUp(() {
    save = _MockSave();
    pick = _MockPick();
  });

  group('started', () {
    blocTest<ProfileFormBloc, ProfileFormState>(
      'builds the draft from the stored profile',
      build: build,
      act: (bloc) => bloc.add(const ProfileFormStarted(completeDriverProfile)),
      expect: () => [
        ProfileFormState(
          status: ProfileFormStatus.ready,
          uid: 'uid-1',
          draft: ProfileDraft.fromProfile(completeDriverProfile),
        ),
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'keeps the stored photo for display',
      build: build,
      act: (bloc) => bloc.add(
        const ProfileFormStarted(
          UserProfile(
            uid: 'uid-1',
            role: UserRole.rider,
            photoUrl: 'file:///a.jpg',
          ),
        ),
      ),
      verify: (bloc) => expect(bloc.state.photoUrl, 'file:///a.jpg'),
    );
  });

  group('field changes', () {
    blocTest<ProfileFormBloc, ProfileFormState>(
      'updates the draft without showing errors before the first submit',
      build: build,
      seed: () => riderReady,
      act: (bloc) =>
          bloc.add(const ProfileFieldChanged(ProfileField.name, 'S')),
      expect: () => [
        riderReady.copyWith(
          draft: const ProfileDraft(
            role: UserRole.rider,
            name: 'S',
          ),
        ),
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'recomputes errors for the current step once errors are shown',
      build: build,
      seed: () => driverReady.copyWith(
        showErrors: true,
        errors: const {ProfileField.name: ProfileFieldError.required},
      ),
      act: (bloc) => bloc
        ..add(const ProfileFieldChanged(ProfileField.name, 'Imran'))
        ..add(const ProfileFieldChanged(ProfileField.cnic, '123')),
      verify: (bloc) {
        expect(bloc.state.errors.keys, {
          ProfileField.cnic,
          ProfileField.licence,
        });
        expect(bloc.state.errors[ProfileField.cnic], ProfileFieldError.invalid);
      },
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'maps every field to its draft value',
      build: build,
      seed: () => driverReady,
      act: (bloc) => bloc
        ..add(const ProfileFieldChanged(ProfileField.email, 'e'))
        ..add(const ProfileFieldChanged(ProfileField.licence, 'l'))
        ..add(const ProfileFieldChanged(ProfileField.vehicleMake, 'm'))
        ..add(const ProfileFieldChanged(ProfileField.vehicleModel, 'o'))
        ..add(const ProfileFieldChanged(ProfileField.plate, 'p')),
      verify: (bloc) {
        final draft = bloc.state.draft;
        expect(
          [
            draft.email,
            draft.licenceNumber,
            draft.vehicleMake,
            draft.vehicleModel,
            draft.plate,
          ],
          ['e', 'l', 'm', 'o', 'p'],
        );
      },
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'ride type and colour selections update the draft',
      build: build,
      seed: () => driverReady,
      act: (bloc) => bloc
        ..add(const ProfileRideTypeSelected(RideType.comfort))
        ..add(const ProfileVehicleColorSelected(VehicleColor.blue)),
      verify: (bloc) {
        expect(bloc.state.draft.rideType, RideType.comfort);
        expect(bloc.state.draft.vehicleColor, VehicleColor.blue);
      },
    );
  });

  group('photo', () {
    blocTest<ProfileFormBloc, ProfileFormState>(
      'a picked photo goes into the draft',
      build: build,
      seed: () => riderReady,
      setUp: () => when(
        () => pick(PhotoSource.gallery),
      ).thenAnswer((_) async => const Ok('/tmp/a.jpg')),
      act: (bloc) => bloc.add(const ProfilePhotoRequested(PhotoSource.gallery)),
      expect: () => [
        riderReady.copyWith(isPickingPhoto: true),
        riderReady.copyWith(
          draft: riderReady.draft.copyWith(newPhotoPath: '/tmp/a.jpg'),
        ),
      ],
      verify: (bloc) => expect(bloc.state.photoUrl, 'file:///tmp/a.jpg'),
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a cancelled pick changes nothing',
      build: build,
      seed: () => riderReady,
      setUp: () =>
          when(() => pick(PhotoSource.camera))
              .thenAnswer((_) async => const Ok(null)),
      act: (bloc) => bloc.add(const ProfilePhotoRequested(PhotoSource.camera)),
      expect: () => [
        riderReady.copyWith(isPickingPhoto: true),
        riderReady,
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a failed pick sets photoFailure and the next change clears it',
      build: build,
      seed: () => riderReady,
      setUp: () => when(
        () => pick(PhotoSource.camera),
      ).thenAnswer((_) async => const Err(UnexpectedFailure())),
      act: (bloc) async {
        bloc.add(const ProfilePhotoRequested(PhotoSource.camera));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProfileFieldChanged(ProfileField.name, 'S'));
      },
      expect: () => [
        riderReady.copyWith(isPickingPhoto: true),
        riderReady.copyWith(photoFailure: const UnexpectedFailure()),
        isA<ProfileFormState>().having(
          (s) => s.photoFailure,
          'failure',
          isNull,
        ),
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a second request while picking is dropped',
      build: build,
      seed: () => riderReady,
      setUp: () => when(() => pick(PhotoSource.gallery)).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Ok('/tmp/a.jpg');
      }),
      act: (bloc) => bloc
        ..add(const ProfilePhotoRequested(PhotoSource.gallery))
        ..add(const ProfilePhotoRequested(PhotoSource.gallery)),
      wait: const Duration(milliseconds: 30),
      verify: (_) => verify(() => pick(PhotoSource.gallery)).called(1),
    );
  });

  group('driver steps', () {
    blocTest<ProfileFormBloc, ProfileFormState>(
      'next with personal errors stays and shows them',
      build: build,
      seed: () => driverReady,
      act: (bloc) => bloc.add(const ProfilePersonalStepSubmitted()),
      expect: () => [
        driverReady.copyWith(
          showErrors: true,
          errors: const {
            ProfileField.name: ProfileFieldError.required,
            ProfileField.cnic: ProfileFieldError.required,
            ProfileField.licence: ProfileFieldError.required,
          },
        ),
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'next with a valid personal step moves to the vehicle step',
      build: build,
      seed: () => driverReady.copyWith(
        showErrors: true,
        draft: validDriverDraft,
      ),
      act: (bloc) => bloc.add(const ProfilePersonalStepSubmitted()),
      verify: (bloc) {
        expect(bloc.state.step, ProfileFormStep.vehicle);
        expect(bloc.state.errors, isEmpty);
        expect(bloc.state.showErrors, isFalse);
      },
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'back returns to the personal step',
      build: build,
      seed: () => driverReady.copyWith(step: ProfileFormStep.vehicle),
      act: (bloc) => bloc.add(const ProfileStepBackRequested()),
      expect: () => [driverReady],
    );
  });

  group('submit', () {
    blocTest<ProfileFormBloc, ProfileFormState>(
      'a rider with a blank name shows errors and does not save',
      build: build,
      seed: () => riderReady,
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      expect: () => [
        riderReady.copyWith(
          showErrors: true,
          errors: const {ProfileField.name: ProfileFieldError.required},
        ),
      ],
      verify: (_) => verifyNever(() => save(any())),
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a driver missing a personal field is sent back to step one',
      build: build,
      seed: () => driverReady.copyWith(
        step: ProfileFormStep.vehicle,
        draft: validDriverDraft.copyWith(cnic: '1'),
      ),
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      verify: (bloc) {
        expect(bloc.state.step, ProfileFormStep.personal);
        expect(bloc.state.errors.keys, {ProfileField.cnic});
        expect(bloc.state.showErrors, isTrue);
        verifyNever(() => save(any()));
      },
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a driver missing only a vehicle field stays on step two',
      build: build,
      seed: () => driverReady.copyWith(
        step: ProfileFormStep.vehicle,
        draft: validDriverDraft.copyWith(plate: ''),
      ),
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      verify: (bloc) {
        expect(bloc.state.step, ProfileFormStep.vehicle);
        expect(bloc.state.errors.keys, {ProfileField.plate});
      },
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a valid rider saves and succeeds',
      build: build,
      seed: () => riderReady.copyWith(draft: validRiderDraft),
      setUp: () =>
          when(() => save(any())).thenAnswer((_) async => const Ok(null)),
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      expect: () => [
        riderReady.copyWith(
          status: ProfileFormStatus.submitting,
          draft: validRiderDraft,
        ),
        riderReady.copyWith(
          status: ProfileFormStatus.success,
          draft: validRiderDraft,
        ),
      ],
      verify: (_) => verify(
        () => save(
          const SaveUserProfileParams(uid: 'uid-1', draft: validRiderDraft),
        ),
      ).called(1),
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a failed save sets the failure and allows another try',
      build: build,
      seed: () => riderReady.copyWith(draft: validRiderDraft),
      setUp: () => when(
        () => save(any()),
      ).thenAnswer((_) async => const Err(ServerFailure())),
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      expect: () => [
        riderReady.copyWith(
          status: ProfileFormStatus.submitting,
          draft: validRiderDraft,
        ),
        riderReady.copyWith(
          status: ProfileFormStatus.failure,
          draft: validRiderDraft,
          failure: const ServerFailure(),
        ),
      ],
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'a double submit saves once',
      build: build,
      seed: () => riderReady.copyWith(draft: validRiderDraft),
      setUp: () => when(() => save(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Ok(null);
      }),
      act: (bloc) => bloc
        ..add(const ProfileFormSubmitted())
        ..add(const ProfileFormSubmitted()),
      wait: const Duration(milliseconds: 30),
      verify: (_) => verify(() => save(any())).called(1),
    );

    blocTest<ProfileFormBloc, ProfileFormState>(
      'submitting before the form started does nothing',
      build: build,
      act: (bloc) => bloc.add(const ProfileFormSubmitted()),
      expect: () => <ProfileFormState>[],
    );
  });

  test('isSaving covers submitting and success', () {
    expect(
      riderReady.copyWith(status: ProfileFormStatus.submitting).isSaving,
      isTrue,
    );
    expect(
      riderReady.copyWith(status: ProfileFormStatus.success).isSaving,
      isTrue,
    );
    expect(riderReady.isSaving, isFalse);
  });
}
