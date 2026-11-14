import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/data/datasources/driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/driver_public_profile_model.dart';
import 'package:rydr/features/profile/data/repositories/driver_directory_repository_impl.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';

import '../../profile_fixtures.dart';

class _MockRemote extends Mock implements DriverDirectoryRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late DriverDirectoryRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = DriverDirectoryRepositoryImpl(remote: remote, logger: logger);
  });

  test('maps a model to an entity', () async {
    when(() => remote.getDriver('d')).thenAnswer(
      (_) async =>
          DriverPublicProfileModel.fromEntity(sampleDriverPublicProfile),
    );
    final result = await repository.getDriver('d');
    expect(
      (result as Ok<DriverPublicProfile?>).value,
      sampleDriverPublicProfile,
    );
  });

  test('an unknown driver is Ok(null)', () async {
    when(() => remote.getDriver('d')).thenAnswer((_) async => null);
    final result = await repository.getDriver('d');
    expect((result as Ok<DriverPublicProfile?>).value, isNull);
  });

  test('a ServerException becomes a ServerFailure', () async {
    when(() => remote.getDriver('d')).thenThrow(const ServerException());
    final result = await repository.getDriver('d');
    expect((result as Err<DriverPublicProfile?>).failure, isA<ServerFailure>());
  });
}
