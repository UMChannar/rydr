import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/usecases/sign_out.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';

import '../../auth_fixtures.dart';

class _MockWatchAuthState extends Mock implements WatchAuthState {}

class _MockSignOut extends Mock implements SignOut {}

void main() {
  late _MockWatchAuthState watchAuthState;
  late _MockSignOut signOut;

  setUp(() {
    watchAuthState = _MockWatchAuthState();
    signOut = _MockSignOut();
  });

  AuthBloc build() =>
      AuthBloc(watchAuthState: watchAuthState, signOut: signOut);

  void stream(List<Result<AuthUser?>> results) {
    when(
      () => watchAuthState(const NoParams()),
    ).thenAnswer((_) => Stream.fromIterable(results));
  }

  blocTest<AuthBloc, AuthState>(
    'unknown -> authenticated',
    setUp: () => stream(const [Ok(testUser)]),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.authenticated, user: testUser),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'unknown -> unauthenticated',
    setUp: () => stream(const [Ok(null)]),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
  );

  blocTest<AuthBloc, AuthState>(
    'a stream error fails closed',
    setUp: () => stream(const [Err(CacheFailure())]),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [const AuthState(status: AuthStatus.unauthenticated)],
  );

  blocTest<AuthBloc, AuthState>(
    'keeps listening after an Err: unauthenticated, then authenticated',
    setUp: () => stream(const [Err(CacheFailure()), Ok(testUser)]),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.unauthenticated),
      const AuthState(status: AuthStatus.authenticated, user: testUser),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'authenticated -> unauthenticated after sign out',
    setUp: () => stream(const [Ok(testUser), Ok(null)]),
    build: build,
    act: (b) => b.add(const AuthSubscriptionRequested()),
    expect: () => [
      const AuthState(status: AuthStatus.authenticated, user: testUser),
      const AuthState(status: AuthStatus.unauthenticated),
    ],
  );

  const signedIn = AuthState(
    status: AuthStatus.authenticated,
    user: testUser,
  );

  blocTest<AuthBloc, AuthState>(
    'sign-out failure sets failure and keeps the user',
    setUp: () {
      stream([]);
      when(
        () => signOut(const NoParams()),
      ).thenAnswer((_) async => const Err<void>(CacheFailure()));
    },
    build: build,
    seed: () => signedIn,
    act: (b) => b.add(const AuthSignOutRequested()),
    expect: () => [
      signedIn.copyWith(isSigningOut: true),
      signedIn.copyWith(failure: const CacheFailure()),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'two identical sign-out failures each emit a failure',
    setUp: () => when(
      () => signOut(const NoParams()),
    ).thenAnswer((_) async => const Err<void>(CacheFailure())),
    build: build,
    seed: () => signedIn,
    act: (b) async {
      b.add(const AuthSignOutRequested());
      await Future<void>.delayed(Duration.zero);
      b.add(const AuthSignOutRequested());
    },
    expect: () => [
      signedIn.copyWith(isSigningOut: true),
      signedIn.copyWith(failure: const CacheFailure()),
      signedIn.copyWith(isSigningOut: true),
      signedIn.copyWith(failure: const CacheFailure()),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'successful sign out toggles the signing-out flag and nothing else',
    setUp: () => when(
      () => signOut(const NoParams()),
    ).thenAnswer((_) async => const Ok<void>(null)),
    build: build,
    seed: () => signedIn,
    act: (b) => b.add(const AuthSignOutRequested()),
    expect: () => [
      signedIn.copyWith(isSigningOut: true),
      signedIn.copyWith(isSigningOut: false),
    ],
  );

  test('a second subscription request restarts the stream', () async {
    final first = StreamController<Result<AuthUser?>>();
    final second = StreamController<Result<AuthUser?>>();
    final streams = [first.stream, second.stream];
    when(
      () => watchAuthState(const NoParams()),
    ).thenAnswer((_) => streams.removeAt(0));
    final bloc = build()..add(const AuthSubscriptionRequested());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AuthSubscriptionRequested());
    await Future<void>.delayed(Duration.zero);

    first.add(const Ok(testUser));
    second.add(const Ok(null));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, AuthStatus.unauthenticated);
    await bloc.close();
    await first.close();
    await second.close();
  });
}
