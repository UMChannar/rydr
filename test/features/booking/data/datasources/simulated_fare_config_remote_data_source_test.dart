import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/data/datasources/simulated_fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';

void main() {
  test('serves the default rates', () async {
    const source = SimulatedFareConfigRemoteDataSource(latency: Duration.zero);

    final model = await source.fetch();

    expect(model.toEntity(), FareConfig.defaults);
  });
}
