import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/watch_user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

/// Follows the signed-in user and exposes their profile. The router reads it
/// to decide between role select and a home shell.
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc({
    required this._watchAuthState,
    required this._watchUserProfile,
  }) : super(const UserProfileState()) {
    on<UserProfileSubscriptionRequested>(
      _onSubscriptionRequested,
      transformer: restartable(),
    );
    on<UserProfileUidChanged>(_onUidChanged, transformer: restartable());
    on<UserProfileRetryRequested>(
      (event, emit) => add(UserProfileUidChanged(state.uid)),
    );
  }

  final WatchAuthState _watchAuthState;
  final WatchUserProfile _watchUserProfile;

  Future<void> _onSubscriptionRequested(
    UserProfileSubscriptionRequested event,
    Emitter<UserProfileState> emit,
  ) {
    var hasUid = false;
    String? lastUid;
    return emit.onEach<Result<AuthUser?>>(
      _watchAuthState(const NoParams()),
      onData: (result) {
        // A stream error keeps the last known user.
        if (result case Ok(:final value)) {
          final uid = value?.uid;
          if (hasUid && uid == lastUid) return;
          hasUid = true;
          lastUid = uid;
          if (!isClosed) add(UserProfileUidChanged(uid));
        }
      },
    );
  }

  Future<void> _onUidChanged(
    UserProfileUidChanged event,
    Emitter<UserProfileState> emit,
  ) async {
    final uid = event.uid;
    if (uid == null) {
      emit(const UserProfileState());
      return;
    }
    emit(UserProfileState(status: UserProfileStatus.loading, uid: uid));
    await emit.forEach<Result<UserProfile>>(
      _watchUserProfile(uid),
      onData: (result) => switch (result) {
        Ok(:final value) => UserProfileState(
          status: UserProfileStatus.success,
          uid: uid,
          profile: value,
        ),
        Err(:final failure) => UserProfileState(
          status: UserProfileStatus.failure,
          uid: uid,
          failure: failure,
        ),
      },
    );
  }
}
