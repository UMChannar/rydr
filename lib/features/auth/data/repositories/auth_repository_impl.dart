import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._remote, required this._logger});

  final AuthRemoteDataSource _remote;
  final AppLogger _logger;

  /// Held in memory so the OTP screen needs no route parameters.
  OtpChallenge? _pending;

  @override
  Stream<Result<AuthUser?>> watchAuthState() => guardStream(
    () => _remote.authStateChanges().map((model) => model?.toEntity()),
    logger: _logger,
  );

  @override
  Future<Result<OtpChallenge>> sendOtp(PhoneNumber phoneNumber) => guard(
    () async {
      final model = await _remote.sendOtp(phoneNumber.e164);
      return _pending = model.toEntity(phoneNumber);
    },
    logger: _logger,
  );

  @override
  Future<Result<OtpChallenge?>> getPendingChallenge() async => Ok(_pending);

  @override
  Future<Result<AuthUser>> verifyOtp({
    required String verificationId,
    required String code,
  }) => guard(() async {
    final model = await _remote.verifyOtp(
      verificationId: verificationId,
      code: code,
    );
    _pending = null;
    return model.toEntity();
  }, logger: _logger);

  @override
  Future<Result<void>> signOut() => guard(() async {
    await _remote.signOut();
    _pending = null;
  }, logger: _logger);
}
