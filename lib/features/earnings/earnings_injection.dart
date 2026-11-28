import 'package:get_it/get_it.dart';
import 'package:rydr/features/earnings/domain/services/earnings_calculator.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';

void registerEarningsFeature(GetIt sl) {
  sl
    ..registerLazySingleton(() => EarningsCalculator(sl()))
    ..registerFactory(() => EarningsBloc(sl(), sl(), sl(), sl(), sl()));
}
