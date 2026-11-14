import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/repositories/driver_directory_repository.dart';

/// Loads the public card of a driver by id. Null means an unknown driver.
class GetDriverProfile implements UseCase<DriverPublicProfile?, String> {
  const GetDriverProfile(this._repository);

  final DriverDirectoryRepository _repository;

  @override
  Future<Result<DriverPublicProfile?>> call(String params) =>
      _repository.getDriver(params);
}
