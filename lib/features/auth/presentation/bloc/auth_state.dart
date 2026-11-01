import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.failure,
    this.isSigningOut = false,
  });

  final AuthStatus status;
  final AuthUser? user;
  final Failure? failure;
  final bool isSigningOut;

  /// Omitting [failure] clears it, so each sign-out attempt starts clean and a
  /// repeated identical failure still reaches listeners.
  AuthState copyWith({Failure? failure, bool? isSigningOut}) => AuthState(
    status: status,
    user: user,
    failure: failure,
    isSigningOut: isSigningOut ?? this.isSigningOut,
  );

  @override
  List<Object?> get props => [status, user, failure, isSigningOut];
}
