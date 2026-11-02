import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';

enum UserProfileStatus { initial, loading, success, failure }

final class UserProfileState extends Equatable {
  const UserProfileState({
    this.status = UserProfileStatus.initial,
    this.uid,
    this.profile,
    this.failure,
  });

  final UserProfileStatus status;

  /// The user the other fields belong to.
  final String? uid;
  final UserProfile? profile;
  final Failure? failure;

  /// Omitting [failure] clears it.
  UserProfileState copyWith({
    UserProfileStatus? status,
    UserProfile? profile,
    Failure? failure,
  }) => UserProfileState(
    status: status ?? this.status,
    uid: uid,
    profile: profile ?? this.profile,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, uid, profile, failure];
}
