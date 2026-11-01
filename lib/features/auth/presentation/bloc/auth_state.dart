import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.failure,
  });

  final AuthStatus status;
  final AuthUser? user;
  final Failure? failure;

  AuthState copyWith({Failure? failure}) =>
      AuthState(status: status, user: user, failure: failure);

  @override
  List<Object?> get props => [status, user, failure];
}
