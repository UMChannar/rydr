import 'package:get_it/get_it.dart';
import 'package:rydr/features/ride_history/domain/services/rider_spend_calculator.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_bloc.dart';

void registerRideHistoryFeature(GetIt sl) {
  sl
    ..registerLazySingleton<RiderSpendCalculator>(
      () => const RiderSpendCalculator(),
    )
    ..registerFactory(() => DriverTripsBloc(sl(), sl()))
    ..registerFactory(() => RiderDashboardBloc(sl(), sl(), sl()));
}
