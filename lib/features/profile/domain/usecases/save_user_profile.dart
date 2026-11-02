import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/profile/domain/entities/driver_details.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/entities/vehicle.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile_params.dart';

class SaveUserProfile implements UseCase<void, SaveUserProfileParams> {
  const SaveUserProfile(this._repository, this._validator);

  final UserProfileRepository _repository;
  final ProfileValidator _validator;

  @override
  Future<Result<void>> call(SaveUserProfileParams params) {
    final role = params.draft.role;
    if (role == null) {
      return Future.value(
        const Err(ValidationFailure('Choose a role before saving.')),
      );
    }
    final errors = _validator.validate(
      params.draft,
      fields: _validator.fieldsFor(role),
    );
    if (errors.isNotEmpty) {
      return Future.value(
        const Err(ValidationFailure('Please fix the highlighted fields.')),
      );
    }

    final draft = _validator.normalize(params.draft);
    final isDriver = role == UserRole.driver;
    final profile = UserProfile(
      uid: params.uid,
      role: role,
      name: draft.name,
      email: isDriver || draft.email.isEmpty ? null : draft.email,
      driverDetails: isDriver
          ? DriverDetails(
              cnic: draft.cnic,
              licenceNumber: draft.licenceNumber,
              rideType: draft.rideType,
              vehicle: Vehicle(
                make: draft.vehicleMake,
                model: draft.vehicleModel,
                color: draft.vehicleColor,
                plate: draft.plate,
              ),
            )
          : null,
    );
    return _repository.saveProfile(profile, newPhotoPath: draft.newPhotoPath);
  }
}
