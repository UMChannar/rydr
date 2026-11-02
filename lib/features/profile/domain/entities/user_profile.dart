import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/driver_details.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    this.role,
    this.name,
    this.email,
    this.photoUrl,
    this.driverDetails,
  });

  final String uid;

  /// Null until the user has picked a role.
  final UserRole? role;
  final String? name;
  final String? email;

  /// A `file://` or `https://` URI the UI can load.
  final String? photoUrl;

  /// Only drivers have these.
  final DriverDetails? driverDetails;

  /// Presence only; the validator owns the format rules. A rider needs a
  /// name, a driver also needs their driver details.
  bool get isComplete {
    final hasName = name != null && name!.trim().isNotEmpty;
    return switch (role) {
      null => false,
      UserRole.rider => hasName,
      UserRole.driver => hasName && driverDetails != null,
    };
  }

  UserProfile copyWith({
    UserRole? role,
    String? name,
    String? email,
    String? photoUrl,
    DriverDetails? driverDetails,
  }) => UserProfile(
    uid: uid,
    role: role ?? this.role,
    name: name ?? this.name,
    email: email ?? this.email,
    photoUrl: photoUrl ?? this.photoUrl,
    driverDetails: driverDetails ?? this.driverDetails,
  );

  @override
  List<Object?> get props => [
    uid,
    role,
    name,
    email,
    photoUrl,
    driverDetails,
  ];
}
