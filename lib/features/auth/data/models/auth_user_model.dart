import 'package:rydr/features/auth/domain/entities/auth_user.dart';

class AuthUserModel {
  const AuthUserModel({required this.uid, required this.phoneNumber});

  factory AuthUserModel.fromEntity(AuthUser user) =>
      AuthUserModel(uid: user.uid, phoneNumber: user.phoneNumber);

  /// Throws [FormatException] or [TypeError] when the map is malformed.
  factory AuthUserModel.fromMap(Map<String, dynamic> map) {
    final uid = map['uid'];
    final phone = map['phone_number'];
    if (uid is! String || phone is! String) {
      throw const FormatException('Malformed auth user');
    }
    return AuthUserModel(uid: uid, phoneNumber: phone);
  }

  final String uid;
  final String phoneNumber;

  AuthUser toEntity() => AuthUser(uid: uid, phoneNumber: phoneNumber);

  Map<String, dynamic> toMap() => {'uid': uid, 'phone_number': phoneNumber};
}
