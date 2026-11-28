import 'package:get_it/get_it.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';

void registerRideHistoryFeature(GetIt sl) {
  sl.registerFactory(() => DriverTripsBloc(sl(), sl()));
}
