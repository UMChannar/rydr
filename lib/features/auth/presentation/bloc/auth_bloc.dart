import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/usecases/sign_out.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this._watchAuthState, required this._signOut})
    : super(const AuthState()) {
    on<AuthSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<AuthSignOutRequested>(_onSignOutRequested, transformer: droppable());
  }

  final WatchAuthState _watchAuthState;
  final SignOut _signOut;

  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) {
    return emit.forEach<Result<AuthUser?>>(
      _watchAuthState(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value?) => AuthState(
          status: AuthStatus.authenticated,
          user: value,
        ),
        // A stream error fails closed: treat the user as signed out.
        Ok() || Err() => const AuthState(status: AuthStatus.unauthenticated),
      },
    );
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isSigningOut: true));
    final result = await _signOut(const NoParams());
    emit(switch (result) {
      Ok() => state.copyWith(isSigningOut: false),
      Err(:final failure) => state.copyWith(
        isSigningOut: false,
        failure: failure,
      ),
    });
  }
}
