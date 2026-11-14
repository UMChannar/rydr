import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';

class MockTripActionsCubit extends MockCubit<TripActionsState>
    implements TripActionsCubit {}

/// A mock cubit whose calls succeed without doing anything.
MockTripActionsCubit stubTripActionsCubit() {
  final cubit = MockTripActionsCubit();
  whenListen(
    cubit,
    const Stream<TripActionsState>.empty(),
    initialState: const TripActionsState(),
  );
  registerFallbackValue(const Coordinates(0, 0));
  when(() => cubit.callDriver(any())).thenAnswer((_) async {});
  when(cubit.callEmergency).thenAnswer((_) async {});
  when(() => cubit.share(any())).thenAnswer((_) async {});
  when(() => cubit.openDirections(any())).thenAnswer((_) async {});
  return cubit;
}

Widget withTripActions(TripActionsCubit cubit, Widget child) =>
    BlocProvider<TripActionsCubit>.value(value: cubit, child: child);
