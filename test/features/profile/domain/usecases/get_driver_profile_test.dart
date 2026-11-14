import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/repositories/driver_directory_repository.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';

import '../../profile_fixtures.dart';

class _MockRepository extends Mock implements DriverDirectoryRepository {}

void main() {
  test('forwards the driver id and the result', () async {
    final repository = _MockRepository();
    when(() => repository.getDriver('d')).thenAnswer(
      (_) async => const Ok<DriverPublicProfile?>(sampleDriverPublicProfile),
    );
    final result = await GetDriverProfile(repository)('d');
    expect(
      (result as Ok<DriverPublicProfile?>).value,
      sampleDriverPublicProfile,
    );
    verify(() => repository.getDriver('d')).called(1);
  });
}
