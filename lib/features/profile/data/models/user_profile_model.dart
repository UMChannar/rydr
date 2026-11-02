import 'package:rydr/features/profile/data/models/driver_details_model.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.uid,
    this.role,
    this.name,
    this.email,
    this.photoUrl,
    this.driver,
  });

  factory UserProfileModel.fromEntity(UserProfile profile) => UserProfileModel(
    uid: profile.uid,
    role: profile.role,
    name: profile.name,
    email: profile.email,
    photoUrl: profile.photoUrl,
    driver: profile.driverDetails == null
        ? null
        : DriverDetailsModel.fromEntity(profile.driverDetails!),
  );

  /// Lenient so profiles written by an older version still load: an unknown
  /// role, a wrong-typed field or damaged driver details read as null. Throws
  /// [FormatException] only when the uid is missing.
  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    final uid = map['uid'];
    if (uid is! String) throw const FormatException('Malformed user profile');
    return UserProfileModel(
      uid: uid,
      role: UserRole.values.asNameMap()[map['role']],
      name: _stringOrNull(map['name']),
      email: _stringOrNull(map['email']),
      photoUrl: _stringOrNull(map['photoUrl']),
      driver: DriverDetailsModel.tryFromMap(map['driver']),
    );
  }

  static String? _stringOrNull(Object? value) => value is String ? value : null;

  final String uid;
  final UserRole? role;
  final String? name;
  final String? email;

  /// Where the stored photo lives. The simulated datasource keeps a file name
  /// here and turns it into a URI when reading.
  final String? photoUrl;
  final DriverDetailsModel? driver;

  UserProfile toEntity() => UserProfile(
    uid: uid,
    role: role,
    name: name,
    email: email,
    photoUrl: photoUrl,
    driverDetails: driver?.toEntity(),
  );

  UserProfileModel copyWith({String? photoUrl}) => UserProfileModel(
    uid: uid,
    role: role,
    name: name,
    email: email,
    photoUrl: photoUrl ?? this.photoUrl,
    driver: driver,
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'role': role?.name,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'driver': driver?.toMap(),
  };
}
