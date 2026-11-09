import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/repositories/payment_methods_repository.dart';

class PaymentMethodsRepositoryImpl implements PaymentMethodsRepository {
  const PaymentMethodsRepositoryImpl({
    required this._remote,
    required this._logger,
  });

  final PaymentMethodsRemoteDataSource _remote;
  final AppLogger _logger;

  /// Cash is always offered, first, even if the remote leaves it out.
  @override
  Future<Result<List<PaymentMethod>>> getPaymentMethods() => guard(() async {
    final methods = [for (final m in await _remote.fetch()) m.toEntity()];
    return [
      const CashPayment(),
      ...methods.where((m) => m is! CashPayment),
    ];
  }, logger: _logger);
}
