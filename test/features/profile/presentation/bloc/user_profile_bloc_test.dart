import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/usecases/watch_user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../../auth/auth_fixtures.dart';
import '../../profile_fixtures.dart';

class _MockWatchAuthState extends Mock implements WatchAuthState {}

class _MockWatchUserProfile extends Mock implements WatchUserProfile {}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  const otherUser = AuthUser(uid: 'uid-2', phoneNumber: '+923009999999');
  const loading1 = UserProfileState(
    status: UserProfileStatus.loading,
    uid: 'uid-1',
  );
  const success1 = UserProfileState(
    status: UserProfileStatus.success,
    uid: 'uid-1',
    profile: testProfileRider,
  );

  late _MockWatchAuthState watchAuthState;
  late _MockWatchUserProfile watchUserProfile;
  late StreamController<Result<AuthUser?>> auth;

  setUp(() {
    watchAuthState = _MockWatchAuthState();
    watchUserProfile = _MockWatchUserProfile();
    auth = StreamController<Result<AuthUser?>>();
    when(
      () => watchAuthState(const NoParams()),
    ).thenAnswer((_) => auth.stream);
  });

  tearDown(() => auth.close());

  UserProfileBloc build() => UserProfileBloc(
    watchAuthState: watchAuthState,
    watchUserProfile: watchUserProfile,
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'signed out stays initial',
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(null));
      await _tick();
    },
    // Bloc always emits its first state, even when equal to the initial one.
    expect: () => [const UserProfileState()],
    verify: (_) => verifyNever(() => watchUserProfile(any())),
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'a signed-in user loads their profile',
    setUp: () => when(
      () => watchUserProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileRider))),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
    },
    expect: () => [loading1, success1],
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'a profile without a role is still a success',
    setUp: () => when(
      () => watchUserProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileNoRole))),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
    },
    expect: () => [
      loading1,
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: testProfileNoRole,
      ),
    ],
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'a failure is surfaced and retry subscribes again',
    setUp: () {
      var calls = 0;
      when(() => watchUserProfile('uid-1')).thenAnswer(
        (_) => Stream.value(
          calls++ == 0
              ? const Err<UserProfile>(CacheFailure())
              : const Ok(testProfileRider),
        ),
      );
    },
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
      b.add(const UserProfileRetryRequested());
      await _tick();
    },
    expect: () => [
      loading1,
      const UserProfileState(
        status: UserProfileStatus.failure,
        uid: 'uid-1',
        failure: CacheFailure(),
      ),
      loading1,
      success1,
    ],
    verify: (_) => verify(() => watchUserProfile('uid-1')).called(2),
  );

  test(
    'switching users drops the old profile and ignores late emissions',
    () async {
      final first = StreamController<Result<UserProfile>>();
      final second = StreamController<Result<UserProfile>>();
      addTearDown(first.close);
      addTearDown(second.close);
      when(() => watchUserProfile('uid-1')).thenAnswer((_) => first.stream);
      when(() => watchUserProfile('uid-2')).thenAnswer((_) => second.stream);
      final bloc = build();
      addTearDown(bloc.close);
      final states = <UserProfileState>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
      first.add(const Ok(testProfileRider));
      await _tick();
      auth.add(const Ok(otherUser));
      await _tick();
      first.add(const Ok(testProfileDriver));
      await _tick();
      second.add(const Ok(UserProfile(uid: 'uid-2')));
      await _tick();
      await sub.cancel();

      expect(states, [
        loading1,
        success1,
        const UserProfileState(status: UserProfileStatus.loading, uid: 'uid-2'),
        const UserProfileState(
          status: UserProfileStatus.success,
          uid: 'uid-2',
          profile: UserProfile(uid: 'uid-2'),
        ),
      ]);
    },
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'signing out clears the profile',
    setUp: () => when(
      () => watchUserProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileDriver))),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
      auth.add(const Ok(null));
      await _tick();
    },
    expect: () => [
      loading1,
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: testProfileDriver,
      ),
      const UserProfileState(),
    ],
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'the same uid again does not restart the profile stream',
    setUp: () => when(
      () => watchUserProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileRider))),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
      auth.add(const Ok(testUser));
      await _tick();
    },
    expect: () => [loading1, success1],
    verify: (_) => verify(() => watchUserProfile('uid-1')).called(1),
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'an auth stream error keeps the last known user',
    setUp: () => when(
      () => watchUserProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileRider))),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
      auth.add(const Err(CacheFailure()));
      await _tick();
    },
    expect: () => [loading1, success1],
  );

  blocTest<UserProfileBloc, UserProfileState>(
    'a live role change is emitted',
    setUp: () => when(() => watchUserProfile('uid-1')).thenAnswer(
      (_) => Stream.fromIterable(const [
        Ok(testProfileNoRole),
        Ok(testProfileDriver),
      ]),
    ),
    build: build,
    act: (b) async {
      b.add(const UserProfileSubscriptionRequested());
      auth.add(const Ok(testUser));
      await _tick();
    },
    expect: () => [
      loading1,
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: testProfileNoRole,
      ),
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: testProfileDriver,
      ),
    ],
    verify: (b) => expect(b.state.profile?.role, UserRole.driver),
  );
}
