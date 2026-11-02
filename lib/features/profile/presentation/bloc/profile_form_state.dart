import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';

enum ProfileFormStatus { initial, ready, submitting, success, failure }

enum ProfileFormStep { personal, vehicle }

final class ProfileFormState extends Equatable {
  const ProfileFormState({
    this.status = ProfileFormStatus.initial,
    this.uid,
    this.draft = const ProfileDraft(),
    this.existingPhotoUrl,
    this.step = ProfileFormStep.personal,
    this.errors = const {},
    this.showErrors = false,
    this.isPickingPhoto = false,
    this.failure,
    this.photoFailure,
  });

  final ProfileFormStatus status;
  final String? uid;
  final ProfileDraft draft;

  /// The photo already stored for the user, shown until a new one is picked.
  final String? existingPhotoUrl;
  final ProfileFormStep step;

  /// Only filled once the user tried to continue ([showErrors]); after that
  /// it follows every edit.
  final Map<ProfileField, ProfileFieldError> errors;
  final bool showErrors;
  final bool isPickingPhoto;

  /// Why saving failed.
  final Failure? failure;

  /// Why picking a photo failed.
  final Failure? photoFailure;

  bool get isSaving =>
      status == ProfileFormStatus.submitting ||
      status == ProfileFormStatus.success;

  /// The newly picked photo as a file URI, else the stored one.
  String? get photoUrl {
    final picked = draft.newPhotoPath;
    return picked == null ? existingPhotoUrl : Uri.file(picked).toString();
  }

  /// Omitting [failure] or [photoFailure] clears it.
  ProfileFormState copyWith({
    ProfileFormStatus? status,
    String? uid,
    ProfileDraft? draft,
    String? existingPhotoUrl,
    ProfileFormStep? step,
    Map<ProfileField, ProfileFieldError>? errors,
    bool? showErrors,
    bool? isPickingPhoto,
    Failure? failure,
    Failure? photoFailure,
  }) => ProfileFormState(
    status: status ?? this.status,
    uid: uid ?? this.uid,
    draft: draft ?? this.draft,
    existingPhotoUrl: existingPhotoUrl ?? this.existingPhotoUrl,
    step: step ?? this.step,
    errors: errors ?? this.errors,
    showErrors: showErrors ?? this.showErrors,
    isPickingPhoto: isPickingPhoto ?? this.isPickingPhoto,
    failure: failure,
    photoFailure: photoFailure,
  );

  @override
  List<Object?> get props => [
    status,
    uid,
    draft,
    existingPhotoUrl,
    step,
    errors,
    showErrors,
    isPickingPhoto,
    failure,
    photoFailure,
  ];
}
