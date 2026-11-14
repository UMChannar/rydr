import 'package:rydr/features/profile/data/models/driver_public_profile_model.dart';

/// The public driver cards. Methods throw `AppException`s.
abstract interface class DriverDirectoryRemoteDataSource {
  /// Null when no driver has [id].
  Future<DriverPublicProfileModel?> getDriver(String id);
}
