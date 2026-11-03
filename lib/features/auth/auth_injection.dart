import 'package:get_it/get_it.dart';
import 'package:rydr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rydr/features/auth/data/datasources/simulated_auth_remote_data_source.dart';
import 'package:rydr/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';
import 'package:rydr/features/auth/domain/services/phone_number_validator.dart';
import 'package:rydr/features/auth/domain/usecases/get_pending_otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/domain/usecases/sign_out.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp.dart';
import 'package:rydr/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';

void registerAuthFeature(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => SimulatedAuthRemoteDataSource(secureStorage: sl(), clock: sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), cleaner: sl(), logger: sl()),
    )
    ..registerLazySingleton<PhoneNumberValidator>(
      () => const PhoneNumberValidator(),
    )
    ..registerLazySingleton(() => SendOtp(sl()))
    ..registerLazySingleton(() => VerifyOtp(sl()))
    ..registerLazySingleton(() => GetPendingOtpChallenge(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(watchAuthState: sl(), signOut: sl()),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => PhoneEntryBloc(sendOtp: sl(), validator: sl()),
    )
    ..registerFactory(
      () => OtpVerifyBloc(
        getPendingOtpChallenge: sl(),
        verifyOtp: sl(),
        sendOtp: sl(),
        ticker: sl(),
      ),
    );
}
