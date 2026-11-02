import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/pick_profile_photo.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile_params.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';

/// Runs the profile form for a rider (one screen) or a driver (two steps).
/// It never navigates: once the profile is saved the router guard moves the
/// user on. Draft contents are never logged.
class ProfileFormBloc extends Bloc<ProfileFormEvent, ProfileFormState> {
  ProfileFormBloc(this._save, this._pickPhoto, this._validator)
    : super(const ProfileFormState()) {
    on<ProfileFormStarted>(_onStarted);
    on<ProfileFieldChanged>(_onFieldChanged);
    on<ProfileRideTypeSelected>(
      (event, emit) => emit(
        state.copyWith(draft: state.draft.copyWith(rideType: event.rideType)),
      ),
    );
    on<ProfileVehicleColorSelected>(
      (event, emit) => emit(
        state.copyWith(
          draft: state.draft.copyWith(vehicleColor: event.color),
        ),
      ),
    );
    on<ProfilePhotoRequested>(_onPhotoRequested, transformer: droppable());
    on<ProfilePersonalStepSubmitted>(_onPersonalStepSubmitted);
    on<ProfileStepBackRequested>(
      (event, emit) => emit(
        state.copyWith(
          step: ProfileFormStep.personal,
          errors: const {},
          showErrors: false,
        ),
      ),
    );
    on<ProfileFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final SaveUserProfile _save;
  final PickProfilePhoto _pickPhoto;
  final ProfileValidator _validator;

  void _onStarted(ProfileFormStarted event, Emitter<ProfileFormState> emit) {
    emit(
      ProfileFormState(
        status: ProfileFormStatus.ready,
        uid: event.profile.uid,
        draft: ProfileDraft.fromProfile(event.profile),
        existingPhotoUrl: event.profile.photoUrl,
      ),
    );
  }

  void _onFieldChanged(
    ProfileFieldChanged event,
    Emitter<ProfileFormState> emit,
  ) {
    final draft = _withField(state.draft, event.field, event.value);
    emit(
      state.copyWith(
        draft: draft,
        errors: state.showErrors
            ? _validator.validate(draft, fields: _currentFields())
            : null,
      ),
    );
  }

  Future<void> _onPhotoRequested(
    ProfilePhotoRequested event,
    Emitter<ProfileFormState> emit,
  ) async {
    emit(state.copyWith(isPickingPhoto: true));
    final result = await _pickPhoto(event.source);
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            isPickingPhoto: false,
            draft: value == null
                ? state.draft
                : state.draft.copyWith(newPhotoPath: value),
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(isPickingPhoto: false, photoFailure: failure));
    }
  }

  void _onPersonalStepSubmitted(
    ProfilePersonalStepSubmitted event,
    Emitter<ProfileFormState> emit,
  ) {
    final errors = _validator.validate(
      state.draft,
      fields: ProfileValidator.driverPersonalFields,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors, showErrors: true));
      return;
    }
    emit(
      state.copyWith(
        step: ProfileFormStep.vehicle,
        errors: const {},
        showErrors: false,
      ),
    );
  }

  Future<void> _onSubmitted(
    ProfileFormSubmitted event,
    Emitter<ProfileFormState> emit,
  ) async {
    final uid = state.uid;
    final role = state.draft.role;
    if (uid == null || role == null) return;

    final errors = _validator.validate(
      state.draft,
      fields: _validator.fieldsFor(role),
    );
    if (errors.isNotEmpty) {
      final personalError = ProfileValidator.driverPersonalFields.any(
        errors.containsKey,
      );
      emit(
        state.copyWith(
          errors: errors,
          showErrors: true,
          step: role == UserRole.driver && personalError
              ? ProfileFormStep.personal
              : null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ProfileFormStatus.submitting,
        errors: const {},
        showErrors: false,
      ),
    );
    final result = await _save(
      SaveUserProfileParams(uid: uid, draft: state.draft),
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: ProfileFormStatus.success));
      case Err(:final failure):
        emit(
          state.copyWith(status: ProfileFormStatus.failure, failure: failure),
        );
    }
  }

  Set<ProfileField> _currentFields() {
    if (state.draft.role != UserRole.driver) {
      return ProfileValidator.riderFields;
    }
    return switch (state.step) {
      ProfileFormStep.personal => ProfileValidator.driverPersonalFields,
      ProfileFormStep.vehicle => ProfileValidator.driverVehicleFields,
    };
  }

  ProfileDraft _withField(ProfileDraft draft, ProfileField field, String v) =>
      switch (field) {
        ProfileField.name => draft.copyWith(name: v),
        ProfileField.email => draft.copyWith(email: v),
        ProfileField.cnic => draft.copyWith(cnic: v),
        ProfileField.licence => draft.copyWith(licenceNumber: v),
        ProfileField.vehicleMake => draft.copyWith(vehicleMake: v),
        ProfileField.vehicleModel => draft.copyWith(vehicleModel: v),
        ProfileField.plate => draft.copyWith(plate: v),
      };
}
