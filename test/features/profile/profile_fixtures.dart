import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

const testProfileNoRole = UserProfile(uid: 'uid-1');
const testProfileRider = UserProfile(uid: 'uid-1', role: UserRole.rider);
const testProfileDriver = UserProfile(uid: 'uid-1', role: UserRole.driver);
