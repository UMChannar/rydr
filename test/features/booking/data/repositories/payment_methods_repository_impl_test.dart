import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/payment_methods_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/payment_method_model.dart';
import 'package:rydr/features/booking/data/repositories/payment_methods_repository_impl.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';

class _MockRemote extends Mock implements PaymentMethodsRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late PaymentMethodsRepositoryImpl repository;
  const cash = PaymentMethodModel(type: 'cash');
  const visa = PaymentMethodModel(type: 'card', brand: 'Visa', last4: '4242');

  setUp(() {
    remote = _MockRemote();
    repository = PaymentMethodsRepositoryImpl(
      remote: remote,
      logger: _MockLogger(),
    );
  });

  Future<List<PaymentMethod>> load() async =>
      (await repository.getPaymentMethods() as Ok<List<PaymentMethod>>).value;

  test('cash is added when the remote leaves it out', () async {
    when(() => remote.fetch()).thenAnswer((_) async => [visa]);
    expect(await load(), [const CashPayment(), visa.toEntity()]);
  });

  test('a duplicate cash is removed and cash comes first', () async {
    when(() => remote.fetch()).thenAnswer((_) async => [visa, cash]);
    expect(await load(), [const CashPayment(), visa.toEntity()]);
  });

  test('a server exception becomes a ServerFailure', () async {
    when(() => remote.fetch()).thenThrow(const ServerException('boom'));
    final result = await repository.getPaymentMethods();
    expect(result, isA<Err<List<PaymentMethod>>>());
    expect((result as Err<List<PaymentMethod>>).failure, isA<ServerFailure>());
  });
}
