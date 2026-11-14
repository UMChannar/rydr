import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/usecases/call_emergency.dart';
import 'package:rydr/features/ride/domain/usecases/dial_phone.dart';
import 'package:rydr/features/ride/domain/usecases/open_directions.dart';
import 'package:rydr/features/ride/domain/usecases/share_text.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';

class _MockDialPhone extends Mock implements DialPhone {}

class _MockCallEmergency extends Mock implements CallEmergency {}

class _MockShareText extends Mock implements ShareText {}

class _MockOpenDirections extends Mock implements OpenDirections {}

void main() {
  late _MockDialPhone dial;
  late _MockCallEmergency emergency;
  late _MockShareText share;
  late _MockOpenDirections directions;
  const point = Coordinates(33.6938, 73.0652);
  const failure = Err<void>(UnexpectedFailure('nope'));

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(point);
  });

  setUp(() {
    dial = _MockDialPhone();
    emergency = _MockCallEmergency();
    share = _MockShareText();
    directions = _MockOpenDirections();
  });

  TripActionsCubit build() =>
      TripActionsCubit(dial, emergency, share, directions);

  blocTest<TripActionsCubit, TripActionsState>(
    'a successful call emits nothing',
    setUp: () => when(() => dial('+920000000000')).thenAnswer(
      (_) async => const Ok(null),
    ),
    build: build,
    act: (cubit) => cubit.callDriver('+920000000000'),
    expect: () => <TripActionsState>[],
    verify: (_) => verify(() => dial('+920000000000')).called(1),
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'a failed call reports the call problem',
    setUp: () => when(() => dial(any())).thenAnswer((_) async => failure),
    build: build,
    act: (cubit) => cubit.callDriver('+920000000000'),
    expect: () => [
      const TripActionsState(problem: TripActionProblem.call, noticeId: 1),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'emergency success emits nothing, failure reports the call problem',
    setUp: () {
      var calls = 0;
      when(() => emergency(any())).thenAnswer(
        (_) async => calls++ == 0 ? const Ok(null) : failure,
      );
    },
    build: build,
    act: (cubit) async {
      await cubit.callEmergency();
      await cubit.callEmergency();
    },
    expect: () => [
      const TripActionsState(problem: TripActionProblem.call, noticeId: 1),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'a failed share reports the share problem',
    setUp: () => when(() => share(any())).thenAnswer((_) async => failure),
    build: build,
    act: (cubit) => cubit.share('hi'),
    expect: () => [
      const TripActionsState(problem: TripActionProblem.share, noticeId: 1),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'failed directions report the directions problem',
    setUp: () => when(() => directions(any())).thenAnswer((_) async => failure),
    build: build,
    act: (cubit) => cubit.openDirections(point),
    expect: () => [
      const TripActionsState(
        problem: TripActionProblem.directions,
        noticeId: 1,
      ),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'the same problem twice still gets a new notice id',
    setUp: () => when(() => dial(any())).thenAnswer((_) async => failure),
    build: build,
    act: (cubit) async {
      await cubit.callDriver('1');
      await cubit.callDriver('1');
    },
    expect: () => [
      const TripActionsState(problem: TripActionProblem.call, noticeId: 1),
      const TripActionsState(problem: TripActionProblem.call, noticeId: 2),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'a tap while another launch is in flight is ignored',
    setUp: () {
      final pending = Completer<Result<void>>();
      when(() => dial(any())).thenAnswer((_) => pending.future);
      when(() => share(any())).thenAnswer((_) async => failure);
      Timer(Duration.zero, () => pending.complete(const Ok(null)));
    },
    build: build,
    act: (cubit) async {
      final first = cubit.callDriver('1');
      await cubit.share('ignored');
      await cubit.callDriver('ignored');
      await first;
    },
    expect: () => <TripActionsState>[],
    verify: (_) {
      verify(() => dial(any())).called(1);
      verifyNever(() => share(any()));
    },
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'works again after a launch that threw',
    setUp: () {
      var calls = 0;
      when(() => dial(any())).thenAnswer((_) async {
        if (calls++ == 0) throw StateError('boom');
        return failure;
      });
    },
    build: build,
    act: (cubit) async {
      await expectLater(cubit.callDriver('1'), throwsStateError);
      await cubit.callDriver('1');
    },
    expect: () => [
      const TripActionsState(problem: TripActionProblem.call, noticeId: 1),
    ],
  );

  blocTest<TripActionsCubit, TripActionsState>(
    'SOS still launches while a share is in flight and never completes',
    setUp: () {
      when(() => share(any()))
          .thenAnswer((_) => Completer<Result<void>>().future);
      when(() => emergency(any())).thenAnswer((_) async => failure);
    },
    build: build,
    act: (cubit) async {
      unawaited(cubit.share('stuck'));
      await cubit.callEmergency();
    },
    expect: () => [
      const TripActionsState(problem: TripActionProblem.call, noticeId: 1),
    ],
    verify: (_) => verify(() => emergency(any())).called(1),
  );
}
